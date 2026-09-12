import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../banner_catalog.dart';
import '../dictionary/reference_cache.dart';

/// Offline-first, integrity-checked source for the complete historical banner
/// timeline. Remote records are additive evidence; audited local records keep
/// precedence when sources overlap.
class HistoricalBannerFeedProvider {
  final http.Client _client;
  final ReferenceCache _cache;
  final String feedUrl;

  static const String defaultFeedUrl =
      'https://raw.githubusercontent.com/Masterain98/Genshin-Wish-Event-History-Data/main/pool.json';
  static const Duration requestTimeout = Duration(seconds: 20);
  static const int maxResponseSizeBytes = 20 * 1024 * 1024;

  HistoricalBannerFeedProvider({
    http.Client? client,
    ReferenceCache? cache,
    this.feedUrl = defaultFeedUrl,
  }) : _client = client ?? http.Client(),
       _cache = cache ?? ReferenceCache();

  Future<List<BannerEntry>> getHistoricalFeed({
    bool forceRefresh = false,
  }) async {
    final cached = await _cache.loadValidCachedData('banner_history');
    if (cached != null && !forceRefresh && !cached.manifest.isExpired) {
      try {
        return parseFeedJson(cached.jsonString);
      } catch (_) {}
    }

    try {
      final bytes = await _fetchBounded(Uri.parse(feedUrl));
      final entries = parseFeedJson(utf8.decode(bytes));
      if (entries.isNotEmpty) {
        await _cache.saveAtomically(
          lang: 'banner_history',
          bytes: bytes,
          manifest: ReferenceManifest(
            provider: 'Genshin-Wish-Event-History-Data',
            sourceUrl: feedUrl,
            fetchedAt: DateTime.now().toUtc(),
            sha256: ReferenceCache.computeSha256(bytes),
            schemaVersion: 1,
            recordCount: entries.length,
            ttlSeconds: 86400,
          ),
        );
        return entries;
      }
    } catch (_) {}

    if (cached != null) {
      try {
        return parseFeedJson(cached.jsonString);
      } catch (_) {}
    }
    return const [];
  }

  static List<BannerEntry> parseFeedJson(String jsonString) {
    final root = json.decode(jsonString);
    if (root is! List) {
      throw const FormatException('Historical banner feed must be a JSON list');
    }
    final entries = <BannerEntry>[];
    for (var index = 0; index < root.length; index++) {
      final raw = root[index];
      if (raw is! Map) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        final gachaType = map['uigf_type']?.toString() ?? '';
        if (gachaType != '301' && gachaType != '400' && gachaType != '302') {
          continue;
        }
        final primaryId = _positiveId(map['up_orange1_item']);
        if (primaryId == null) continue;
        final start = _parseWallClock(map['start_time']);
        final end = _parseWallClock(map['end_time']);
        if (start == null || end == null || !start.isBefore(end)) continue;
        final secondaryId = gachaType == '302'
            ? _positiveId(map['up_orange2_item'])
            : null;
        final version = map['version']?.toString().trim();
        final phase = int.tryParse(map['order']?.toString() ?? '') ?? 0;
        if (version == null || version.isEmpty || phase <= 0) continue;
        entries.add(
          BannerEntry.serverRelative(
            id: 'history_${version}_${phase}_${gachaType}_$primaryId',
            version: version,
            phase: phase,
            gachaType: gachaType,
            featuredItemId: primaryId,
            featuredName:
                BannerCatalog.getCanonicalName(primaryId) ?? 'Item $primaryId',
            secondaryFeaturedItemId: secondaryId,
            secondaryFeaturedName: secondaryId == null
                ? null
                : BannerCatalog.getCanonicalName(secondaryId) ??
                      'Item $secondaryId',
            serverRelativeStart: start,
            serverRelativeEnd: end,
          ),
        );
      } catch (_) {
        // A malformed upstream row cannot invalidate the verified set.
      }
    }
    return entries;
  }

  static String? _positiveId(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == '0') return null;
    return text;
  }

  static DateTime? _parseWallClock(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    final parsed = DateTime.tryParse(text.replaceAll('/', '-'));
    if (parsed == null) return null;
    return DateTime.utc(
      parsed.year,
      parsed.month,
      parsed.day,
      parsed.hour,
      parsed.minute,
      parsed.second,
    );
  }

  Future<Uint8List> _fetchBounded(Uri uri) async {
    final request = http.Request('GET', uri)
      ..headers['User-Agent'] = 'Gachy Desktop (Windows)';
    final response = await _client.send(request).timeout(requestTimeout);
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode} for $uri');
    }
    if ((response.contentLength ?? 0) > maxResponseSizeBytes) {
      throw const FormatException('Historical banner feed exceeded 20 MB');
    }
    final builder = BytesBuilder();
    await for (final chunk in response.stream) {
      builder.add(chunk);
      if (builder.length > maxResponseSizeBytes) {
        throw const FormatException('Historical banner feed exceeded 20 MB');
      }
    }
    return builder.takeBytes();
  }
}
