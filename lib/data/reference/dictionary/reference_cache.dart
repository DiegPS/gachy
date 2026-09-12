import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'compact_cross_locale_index.dart';

class ReferenceManifest {
  final String provider;
  final String sourceUrl;
  final DateTime fetchedAt;
  final String sha256;
  final int schemaVersion;
  final int recordCount;
  final String? etag;
  final String? lastModified;
  final int ttlSeconds;

  const ReferenceManifest({
    this.provider = 'UIGF-org',
    required this.sourceUrl,
    required this.fetchedAt,
    required this.sha256,
    this.schemaVersion = 1,
    required this.recordCount,
    this.etag,
    this.lastModified,
    this.ttlSeconds = 86400, // 24 hours
  });

  bool get isExpired {
    final expiry = fetchedAt.add(Duration(seconds: ttlSeconds));
    return DateTime.now().toUtc().isAfter(expiry);
  }

  Map<String, dynamic> toJson() => {
    'provider': provider,
    'sourceUrl': sourceUrl,
    'fetchedAt': fetchedAt.toIso8601String(),
    'sha256': sha256,
    'schemaVersion': schemaVersion,
    'recordCount': recordCount,
    'etag': etag,
    'lastModified': lastModified,
    'ttlSeconds': ttlSeconds,
  };

  factory ReferenceManifest.fromJson(Map<String, dynamic> json) {
    return ReferenceManifest(
      provider: json['provider'] as String? ?? 'UIGF-org',
      sourceUrl: json['sourceUrl'] as String? ?? '',
      fetchedAt: DateTime.parse(json['fetchedAt'] as String).toUtc(),
      sha256: json['sha256'] as String,
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      recordCount: json['recordCount'] as int? ?? 0,
      etag: json['etag'] as String?,
      lastModified: json['lastModified'] as String?,
      ttlSeconds: json['ttlSeconds'] as int? ?? 86400,
    );
  }
}

class ReferenceCache {
  final Directory cacheDir;

  ReferenceCache({Directory? cacheDir})
    : cacheDir = cacheDir ?? _defaultCacheDir();

  static Directory _defaultCacheDir() {
    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData != null && localAppData.isNotEmpty) {
      return Directory(
        p.join(localAppData, 'Gachy', 'reference', 'uigf', 'genshin'),
      );
    }
    return Directory(
      p.join(
        Directory.systemTemp.path,
        'Gachy',
        'reference',
        'uigf',
        'genshin',
      ),
    );
  }

  File _dataFile(String lang) => File(p.join(cacheDir.path, '$lang.json'));
  File _tempFile(String lang) => File(p.join(cacheDir.path, '$lang.json.tmp'));
  File _manifestFile(String lang) =>
      File(p.join(cacheDir.path, 'manifest_$lang.json'));

  File get _crossLocaleIndexFile =>
      File(p.join(cacheDir.path, 'cross_locale_identity_index.json'));
  File get _crossLocaleIndexTempFile =>
      File(p.join(cacheDir.path, 'cross_locale_identity_index.json.tmp'));

  /// Lists all language codes currently cached on disk.
  ///
  /// Ignores manifest files (`manifest_*.json`), global index files (`cross_locale_*.json`),
  /// temporary files (`*.tmp`), and non-json files.
  Future<List<String>> listCachedLangs() async {
    if (!await cacheDir.exists()) return const [];
    final langs = <String>[];
    await for (final entity in cacheDir.list()) {
      if (entity is File) {
        final filename = p.basename(entity.path);
        if (filename.endsWith('.json') &&
            !filename.startsWith('manifest_') &&
            !filename.startsWith('cross_locale_') &&
            !filename.endsWith('.tmp')) {
          final lang = filename.substring(0, filename.length - 5);
          if (lang.isNotEmpty) {
            langs.add(lang);
          }
        }
      }
    }
    return langs;
  }

  /// Loads cached [CompactCrossLocaleIndex] from disk if available and valid.
  Future<CompactCrossLocaleIndex?> loadValidCrossLocaleIndex() async {
    final file = _crossLocaleIndexFile;
    if (!await file.exists()) return null;
    try {
      final content = await file.readAsString();
      final decoded = json.decode(content);
      if (decoded is! Map<String, dynamic>) return null;
      return CompactCrossLocaleIndex.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  /// Atomically saves [index] to disk.
  Future<void> saveCrossLocaleIndex(CompactCrossLocaleIndex index) async {
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    final tempFile = _crossLocaleIndexTempFile;
    final file = _crossLocaleIndexFile;

    try {
      final jsonString = json.encode(index.toJson());
      await tempFile.writeAsString(jsonString, flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tempFile.rename(file.path);
    } catch (e) {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Computes SHA-256 hexadecimal digest for raw bytes.
  static String computeSha256(Uint8List bytes) {
    return sha256.convert(bytes).toString();
  }

  /// Loads cached raw JSON string for [lang] only if the file exists and its
  /// SHA-256 digest strictly matches the manifest.
  ///
  /// Enforces Phase 5.5 Invariant 5:
  /// A crash between file replacement and manifest replacement must never
  /// activate mismatched state.
  Future<({String jsonString, ReferenceManifest manifest})?>
  loadValidCachedData(String lang) async {
    final dataFile = _dataFile(lang);
    final manifestFile = _manifestFile(lang);

    if (!await dataFile.exists() || !await manifestFile.exists()) {
      return null;
    }

    try {
      final manifestJson = json.decode(await manifestFile.readAsString());
      if (manifestJson is! Map<String, dynamic>) return null;
      final manifest = ReferenceManifest.fromJson(manifestJson);

      final fileBytes = await dataFile.readAsBytes();
      final actualSha = computeSha256(fileBytes);

      // Strict integrity check
      if (actualSha.toLowerCase() != manifest.sha256.toLowerCase()) {
        // Mismatch detected (possible crash during write). Reject cache safely.
        return null;
      }

      final jsonString = utf8.decode(fileBytes);
      return (jsonString: jsonString, manifest: manifest);
    } catch (_) {
      return null;
    }
  }

  /// Atomically writes [bytes] and its [manifest] to disk.
  ///
  /// Protocol:
  /// 1. Ensure target directory exists.
  /// 2. Write [bytes] to temporary file `$lang.json.tmp`.
  /// 3. Verify SHA-256 matches manifest.
  /// 4. Atomically rename/replace `$lang.json.tmp` -> `$lang.json`.
  /// 5. Write `manifest_$lang.json`.
  /// 6. Clean up temporary files on any failure.
  Future<void> saveAtomically({
    required String lang,
    required Uint8List bytes,
    required ReferenceManifest manifest,
  }) async {
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }

    final tempFile = _tempFile(lang);
    final dataFile = _dataFile(lang);
    final manifestFile = _manifestFile(lang);

    try {
      // 1. Write to temp file
      await tempFile.writeAsBytes(bytes, flush: true);

      // 2. Validate written bytes checksum
      final writtenSha = computeSha256(await tempFile.readAsBytes());
      if (writtenSha.toLowerCase() != manifest.sha256.toLowerCase()) {
        throw StateError('Written cache bytes SHA-256 does not match manifest');
      }

      // 3. Atomic rename/replace
      if (await dataFile.exists()) {
        await dataFile.delete();
      }
      await tempFile.rename(dataFile.path);

      // 4. Write manifest
      final manifestContent = const JsonEncoder.withIndent('  ')
          .convert(manifest.toJson());
      await manifestFile.writeAsString(manifestContent, flush: true);
    } catch (e) {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Clears cache files for a specific language or all languages.
  Future<void> clear({String? lang}) async {
    if (lang != null) {
      final df = _dataFile(lang);
      final mf = _manifestFile(lang);
      final tf = _tempFile(lang);
      if (await df.exists()) await df.delete();
      if (await mf.exists()) await mf.delete();
      if (await tf.exists()) await tf.delete();
    } else if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
  }
}
