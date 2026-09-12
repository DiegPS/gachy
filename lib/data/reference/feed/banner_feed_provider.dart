import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../dictionary/reference_cache.dart';
import 'current_banner_watcher_models.dart';

class BannerFeedProvider {
  final http.Client _client;
  final ReferenceCache _cache;
  final String feedUrl;

  static const int maxResponseSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const Duration requestTimeout = Duration(seconds: 15);
  static const String defaultFeedUrl =
      'https://raw.githubusercontent.com/UIGF-org/CurrentBannerWatcher/main/banner-data.json';

  BannerFeedProvider({
    http.Client? client,
    ReferenceCache? cache,
    this.feedUrl = defaultFeedUrl,
  }) : _client = client ?? http.Client(),
       _cache = cache ?? ReferenceCache();

  /// Loads the CurrentBannerWatcher snapshot feed.
  ///
  /// Offline-First:
  /// 1. If not [forceRefresh], checks local valid cache.
  /// 2. If online: fetches from GitHub raw endpoint with bounded size and retries.
  /// 3. Validates structure and saves atomically.
  /// 4. If network fails, falls back to local cache if present.
  Future<List<CurrentBannerWatcherEntry>> getBannerFeed({
    bool forceRefresh = false,
  }) async {
    // 1. Check cached feed
    final cached = await _cache.loadValidCachedData('cbw_snapshot');
    if (cached != null && !forceRefresh && !cached.manifest.isExpired) {
      try {
        return parseFeedJson(cached.jsonString);
      } catch (_) {}
    }

    // 2. Fetch from network
    try {
      final fetched = await _fetchFromNetwork();
      if (fetched != null && fetched.isNotEmpty) {
        return fetched;
      }
    } catch (_) {
      // Network failure
    }

    // 3. Fallback to cached version if network failed
    if (cached != null) {
      try {
        return parseFeedJson(cached.jsonString);
      } catch (_) {}
    }

    return const [];
  }

  /// Parses raw JSON string into a list of [CurrentBannerWatcherEntry].
  static List<CurrentBannerWatcherEntry> parseFeedJson(String jsonString) {
    final decoded = json.decode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Banner feed root must be a JSON object');
    }

    final entries = <CurrentBannerWatcherEntry>[];
    for (final entry in decoded.entries) {
      final announcementId = entry.key;
      final val = entry.value;
      if (val is Map) {
        try {
          final bannerEntry = CurrentBannerWatcherEntry.fromJson(
            announcementId,
            Map<String, dynamic>.from(val),
          );
          entries.add(bannerEntry);
        } catch (_) {
          // Skip malformed individual entries
        }
      }
    }

    return entries;
  }

  Future<List<CurrentBannerWatcherEntry>?> _fetchFromNetwork() async {
    final url = Uri.parse(feedUrl);
    Uint8List? responseBytes;
    String? etag;
    String? lastModified;

    int attempts = 0;
    const maxAttempts = 3;
    Duration delay = const Duration(milliseconds: 300);

    while (attempts < maxAttempts) {
      attempts++;
      try {
        final request = http.Request('GET', url);
        request.headers['User-Agent'] = 'Gachy Desktop (Windows)';

        final streamed = await _client.send(request).timeout(requestTimeout);

        if (streamed.statusCode != 200) {
          throw HttpException('HTTP ${streamed.statusCode} for $url');
        }

        etag = streamed.headers['etag'];
        lastModified = streamed.headers['last-modified'];

        final contentLength = streamed.contentLength;
        if (contentLength != null && contentLength > maxResponseSizeBytes) {
          throw const FormatException(
            'Banner feed response exceeded 5 MB limit',
          );
        }

        final bytesBuilder = BytesBuilder();
        await for (final chunk in streamed.stream) {
          bytesBuilder.add(chunk);
          if (bytesBuilder.length > maxResponseSizeBytes) {
            throw const FormatException(
              'Banner feed response exceeded 5 MB limit',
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

    final jsonString = utf8.decode(responseBytes);
    final entries = parseFeedJson(jsonString);

    final sha = ReferenceCache.computeSha256(responseBytes);
    final manifest = ReferenceManifest(
      sourceUrl: url.toString(),
      fetchedAt: DateTime.now().toUtc(),
      sha256: sha,
      recordCount: entries.length,
      etag: etag,
      lastModified: lastModified,
      ttlSeconds: 86400,
    );

    await _cache.saveAtomically(
      lang: 'cbw_snapshot',
      bytes: responseBytes,
      manifest: manifest,
    );

    return entries;
  }
}
