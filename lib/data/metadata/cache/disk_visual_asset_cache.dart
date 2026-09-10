import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../domain/models/wish.dart';
import '../models/visual_asset_descriptor.dart';
import '../models/visual_asset_type.dart';
import 'visual_asset_cache.dart';

class DiskVisualAssetCache implements VisualAssetCache {
  final http.Client _client;
  final Directory? customBaseDir;
  final Map<String, Future<File?>> _inFlightRequests = {};
  final Map<String, DateTime> _negativeCache = {};

  static const Duration defaultNegativeTtl = Duration(hours: 6);
  static const int maxAssetSizeBytes = 5 * 1024 * 1024; // 5 MB

  DiskVisualAssetCache({http.Client? client, this.customBaseDir})
    : _client = client ?? http.Client();

  Future<Directory> _getBaseDirectory() async {
    if (customBaseDir != null) {
      return customBaseDir!;
    }
    final appSupport = await getApplicationSupportDirectory();
    return Directory(p.join(appSupport.path, 'cache', 'images'));
  }

  Future<void> clearAllFiles() async {
    final directory = await _getBaseDirectory();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
    _negativeCache.clear();
    _inFlightRequests.clear();
  }

  String _cacheKey(String canonicalItemId, VisualAssetType type) =>
      '$canonicalItemId:${type.name}';

  @override
  bool isNegativelyCached(String canonicalItemId, VisualAssetType type) {
    final key = _cacheKey(canonicalItemId, type);
    final expiry = _negativeCache[key];
    if (expiry == null) return false;
    if (DateTime.now().isAfter(expiry)) {
      _negativeCache.remove(key);
      return false;
    }
    return true;
  }

  @override
  void recordNegativeCache(
    String canonicalItemId,
    VisualAssetType type, {
    Duration? ttl,
  }) {
    final key = _cacheKey(canonicalItemId, type);
    final effectiveTtl = ttl ?? defaultNegativeTtl;
    _negativeCache[key] = DateTime.now().add(effectiveTtl);
  }

  @override
  void clearNegativeCache() {
    _negativeCache.clear();
  }

  @override
  void clearNegativeCacheFor(String canonicalItemId, [VisualAssetType? type]) {
    if (type != null) {
      _negativeCache.remove(_cacheKey(canonicalItemId, type));
    } else {
      for (final t in VisualAssetType.values) {
        _negativeCache.remove(_cacheKey(canonicalItemId, t));
      }
    }
  }

  /// Locates the asset directory for a canonical item.
  /// Looks in `characters/{canonicalItemId}`, `weapons/{canonicalItemId}`, or directly `{canonicalItemId}`.
  Future<Directory> _resolveAssetDir(
    String canonicalItemId, {
    WishItemType? itemType,
  }) async {
    final baseDir = await _getBaseDirectory();
    if (itemType != null) {
      final category = itemType == WishItemType.weapon
          ? 'weapons'
          : 'characters';
      return Directory(p.join(baseDir.path, category, canonicalItemId));
    }

    // Check if exists in characters or weapons first
    final charDir = Directory(
      p.join(baseDir.path, 'characters', canonicalItemId),
    );
    if (charDir.existsSync()) return charDir;

    final weaponDir = Directory(
      p.join(baseDir.path, 'weapons', canonicalItemId),
    );
    if (weaponDir.existsSync()) return weaponDir;

    final flatDir = Directory(p.join(baseDir.path, canonicalItemId));
    if (flatDir.existsSync()) return flatDir;

    // Default to flat canonicalItemId or characters
    return Directory(p.join(baseDir.path, canonicalItemId));
  }

  File? _findExistingValidFile(Directory dir, String assetName) {
    if (!dir.existsSync()) return null;

    final files = dir.listSync().whereType<File>();
    for (final file in files) {
      final base = p.basenameWithoutExtension(file.path);
      final ext = p.extension(file.path);
      if (base == assetName && ext != '.json' && ext != '.tmp') {
        if (file.lengthSync() > 0) {
          return file;
        } else {
          // Corrupted 0-byte file; delete immediately
          try {
            file.deleteSync();
          } catch (_) {}
        }
      }
    }
    return null;
  }

  @override
  Future<File?> getCachedFile({
    required String canonicalItemId,
    required VisualAssetType type,
    WishItemType? itemType,
  }) async {
    final baseDir = await _getBaseDirectory();

    // 1. Check categorized dirs
    if (itemType != null) {
      final category = itemType == WishItemType.weapon
          ? 'weapons'
          : 'characters';
      final dir = Directory(p.join(baseDir.path, category, canonicalItemId));
      final file = _findExistingValidFile(dir, type.name);
      if (file != null) return file;
    } else {
      final charDir = Directory(
        p.join(baseDir.path, 'characters', canonicalItemId),
      );
      final charFile = _findExistingValidFile(charDir, type.name);
      if (charFile != null) return charFile;

      final weaponDir = Directory(
        p.join(baseDir.path, 'weapons', canonicalItemId),
      );
      final weaponFile = _findExistingValidFile(weaponDir, type.name);
      if (weaponFile != null) return weaponFile;
    }

    // 2. Check flat dir
    final flatDir = Directory(p.join(baseDir.path, canonicalItemId));
    return _findExistingValidFile(flatDir, type.name);
  }

  static String _extensionForContentType(String contentType) {
    final ct = contentType.toLowerCase().trim();
    if (ct.contains('image/webp')) return '.webp';
    if (ct.contains('image/png')) return '.png';
    if (ct.contains('image/jpeg') || ct.contains('image/jpg')) return '.jpg';
    if (ct.contains('image/svg+xml')) return '.svg';
    if (ct.contains('image/gif')) return '.gif';
    return '.png';
  }

  static bool _isHtmlOrText(Uint8List bytes) {
    final sampleLength = bytes.length < 128 ? bytes.length : 128;
    final sample = utf8
        .decode(bytes.sublist(0, sampleLength), allowMalformed: true)
        .toLowerCase();
    return sample.contains('<!doctype html') ||
        sample.contains('<html') ||
        sample.contains('<head') ||
        sample.contains('<body');
  }

  @override
  Future<File?> storeAsset({
    required String canonicalItemId,
    required String internalAssetName,
    required VisualAssetType type,
    required Uint8List bytes,
    required String contentType,
    required String originId,
    required Uri remoteUri,
    WishItemType? itemType,
  }) async {
    if (bytes.isEmpty ||
        bytes.length > maxAssetSizeBytes ||
        _isHtmlOrText(bytes)) {
      return null;
    }

    final targetDir = await _resolveAssetDir(
      canonicalItemId,
      itemType: itemType,
    );
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    final ext = _extensionForContentType(contentType);
    final targetPath = p.join(targetDir.path, '${type.name}$ext');
    final tmpPath = p.join(
      targetDir.path,
      '${type.name}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );

    // Atomic write
    final tmpFile = File(tmpPath);
    await tmpFile.writeAsBytes(bytes, flush: true);

    final targetFile = File(targetPath);
    if (targetFile.existsSync()) {
      try {
        targetFile.deleteSync();
      } catch (_) {}
    }
    await tmpFile.rename(targetFile.path);

    // Write companion metadata
    final sha256Hash = sha256.convert(bytes).toString();
    final metaFile = File(p.join(targetDir.path, '${type.name}.meta.json'));
    final metaContent = {
      'canonicalItemId': canonicalItemId,
      'internalAssetName': internalAssetName,
      'assetType': type.name,
      'successfulOriginId': originId,
      'sourceUrl': remoteUri.toString(),
      'contentType': contentType,
      'sha256': sha256Hash,
      'fetchedAt': DateTime.now().toUtc().toIso8601String(),
      'sizeBytes': bytes.length,
    };
    await metaFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(metaContent),
      flush: true,
    );

    return targetFile;
  }

  @override
  Future<File?> resolve(VisualAssetDescriptor asset) async {
    final key = _cacheKey(asset.canonicalItemId, asset.assetType);

    // 1. Negative cache guard
    if (isNegativelyCached(asset.canonicalItemId, asset.assetType)) {
      return null;
    }

    // 2. Existing disk cache check
    final existingFile = await getCachedFile(
      canonicalItemId: asset.canonicalItemId,
      type: asset.assetType,
    );
    if (existingFile != null) {
      return existingFile;
    }

    // 3. In-flight request deduplication
    final inFlight = _inFlightRequests[key];
    if (inFlight != null) {
      return inFlight;
    }

    // 4. Download from descriptor remoteUri if present
    final remoteUri = asset.remoteUri;
    if (remoteUri == null) {
      return null;
    }

    final future = _fetchAndCache(asset, remoteUri, key);
    _inFlightRequests[key] = future;
    try {
      return await future;
    } finally {
      _inFlightRequests.remove(key);
    }
  }

  Future<File?> _fetchAndCache(
    VisualAssetDescriptor asset,
    Uri remoteUri,
    String cacheKey,
  ) async {
    try {
      final response = await _client
          .get(
            remoteUri,
            headers: {
              'Accept': 'image/webp,image/png,image/*;q=0.8',
              'User-Agent': 'Wishi/1.0',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 404) {
        recordNegativeCache(
          asset.canonicalItemId,
          asset.assetType,
          ttl: defaultNegativeTtl,
        );
        return null;
      }

      if (response.statusCode != 200) {
        recordNegativeCache(
          asset.canonicalItemId,
          asset.assetType,
          ttl: const Duration(minutes: 5),
        );
        return null;
      }

      final contentType = response.headers['content-type'] ?? '';
      if (!contentType.toLowerCase().contains('image/')) {
        recordNegativeCache(
          asset.canonicalItemId,
          asset.assetType,
          ttl: defaultNegativeTtl,
        );
        return null;
      }

      final bytes = response.bodyBytes;
      if (bytes.isEmpty ||
          bytes.length > maxAssetSizeBytes ||
          _isHtmlOrText(bytes)) {
        recordNegativeCache(
          asset.canonicalItemId,
          asset.assetType,
          ttl: defaultNegativeTtl,
        );
        return null;
      }

      return await storeAsset(
        canonicalItemId: asset.canonicalItemId,
        internalAssetName: asset.internalAssetName,
        type: asset.assetType,
        bytes: bytes,
        contentType: contentType,
        originId: asset.originId,
        remoteUri: remoteUri,
      );
    } catch (_) {
      recordNegativeCache(
        asset.canonicalItemId,
        asset.assetType,
        ttl: const Duration(minutes: 5),
      );
      return null;
    }
  }
}
