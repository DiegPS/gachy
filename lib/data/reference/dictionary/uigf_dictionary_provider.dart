import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'reference_cache.dart';
import 'uigf_dictionary.dart';
import 'uigf_dictionary_locale_mapper.dart';

class UigfDictionaryProvider {
  final http.Client _client;
  final ReferenceCache _cache;
  final String apiBaseUrl;

  static const int maxResponseSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const Duration requestTimeout = Duration(seconds: 15);

  UigfDictionaryProvider({
    http.Client? client,
    ReferenceCache? cache,
    this.apiBaseUrl = 'https://api.uigf.org/dict/genshin',
  }) : _client = client ?? http.Client(),
       _cache = cache ?? ReferenceCache();

  /// Loads the dictionary for [rawLocale].
  ///
  /// Workflow:
  /// 1. Map [rawLocale] to UIGF dictionary language code (e.g. 'es-es' -> 'es').
  ///    If unsupported (e.g. 'it-it', 'tr-tr'), returns null without making network requests.
  /// 2. If [forceRefresh] is false: checks local valid cache. If valid and not expired, returns it.
  /// 3. If online: fetches from https://api.uigf.org/dict/genshin/{lang}.json with timeout,
  ///    bounded size, and retries.
  /// 4. Validates map structure and positive numeric IDs.
  /// 5. Saves atomically to [ReferenceCache].
  /// 6. If network fails and a cached version exists, returns cached version regardless of TTL.
  Future<UigfDictionary?> getDictionary(
    String? rawLocale, {
    bool forceRefresh = false,
  }) async {
    final lang = UigfDictionaryLocaleMapper.toDictionaryLang(rawLocale);
    if (lang == null) {
      // Unsupported dictionary locale
      return null;
    }

    // 1. Check local cache
    final cached = await _cache.loadValidCachedData(lang);
    if (cached != null && !forceRefresh && !cached.manifest.isExpired) {
      try {
        final decoded = json.decode(cached.jsonString) as Map<String, dynamic>;
        return UigfDictionary.fromJson(
          lang,
          decoded,
          sha256: cached.manifest.sha256,
          fetchedAt: cached.manifest.fetchedAt,
        );
      } catch (_) {
        // Fall through to network fetch if local decode fails
      }
    }

    // 2. Fetch from network
    try {
      final fetched = await _fetchFromNetwork(lang);
      if (fetched != null) {
        return fetched;
      }
    } catch (_) {
      // Network failure
    }

    // 3. Fallback to cached version if network failed (even if stale)
    if (cached != null) {
      try {
        final decoded = json.decode(cached.jsonString) as Map<String, dynamic>;
        return UigfDictionary.fromJson(
          lang,
          decoded,
          sha256: cached.manifest.sha256,
          fetchedAt: cached.manifest.fetchedAt,
        );
      } catch (_) {}
    }

    return null;
  }

  Future<UigfDictionary?> _fetchFromNetwork(String lang) async {
    final url = Uri.parse('$apiBaseUrl/$lang.json');
    Uint8List? responseBytes;
    String? etag;
    String? lastModified;

    // Retry loop with exponential backoff (max 2 retries)
    int attempts = 0;
    const maxAttempts = 3;
    Duration delay = const Duration(milliseconds: 300);

    while (attempts < maxAttempts) {
      attempts++;
      try {
        final request = http.Request('GET', url);
        request.headers['User-Agent'] = 'Wishi Desktop (Windows)';

        final streamed = await _client.send(request).timeout(requestTimeout);

        if (streamed.statusCode != 200) {
          throw HttpException('HTTP ${streamed.statusCode} for $url');
        }

        etag = streamed.headers['etag'];
        lastModified = streamed.headers['last-modified'];

        final contentLength = streamed.contentLength;
        if (contentLength != null && contentLength > maxResponseSizeBytes) {
          throw const FormatException(
            'UIGF dictionary response exceeded 5 MB limit',
          );
        }

        final bytesBuilder = BytesBuilder();
        await for (final chunk in streamed.stream) {
          bytesBuilder.add(chunk);
          if (bytesBuilder.length > maxResponseSizeBytes) {
            throw const FormatException(
              'UIGF dictionary response exceeded 5 MB limit',
            );
          }
        }

        responseBytes = bytesBuilder.takeBytes();
        break;
      } catch (e) {
        if (attempts >= maxAttempts) rethrow;
        await Future.delayed(delay);
        delay *= 2;
      }
    }

    if (responseBytes == null || responseBytes.isEmpty) {
      return null;
    }

    // Parse and validate
    final jsonString = utf8.decode(responseBytes);
    final decoded = json.decode(jsonString);
    if (decoded is! Map<String, dynamic> || decoded.isEmpty) {
      throw const FormatException(
        'UIGF dictionary must be a non-empty JSON object',
      );
    }

    final sha = ReferenceCache.computeSha256(responseBytes);
    final dict = UigfDictionary.fromJson(
      lang,
      decoded,
      sha256: sha,
      fetchedAt: DateTime.now().toUtc(),
    );

    if (dict.count == 0) {
      throw const FormatException(
        'No valid item IDs found in dictionary payload',
      );
    }

    // Atomic persistence
    final manifest = ReferenceManifest(
      sourceUrl: url.toString(),
      fetchedAt: DateTime.now().toUtc(),
      sha256: sha,
      recordCount: dict.count,
      etag: etag,
      lastModified: lastModified,
    );

    await _cache.saveAtomically(
      lang: lang,
      bytes: responseBytes,
      manifest: manifest,
    );

    return dict;
  }
}
