import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../models/visual_asset_type.dart';
import '../origins/enka_visual_asset_origin.dart';
import '../origins/nanoka_visual_asset_origin.dart';
import '../origins/project_amber_visual_asset_origin.dart';
import '../origins/visual_asset_origin.dart';

/// Result of a successful asset fetch through the resolver.
class DownloadedAssetResult {
  final String originId;
  final Uri remoteUri;
  final Uint8List bytes;
  final String contentType;
  final String sha256Hash;

  DownloadedAssetResult({
    required this.originId,
    required this.remoteUri,
    required this.bytes,
    required this.contentType,
    required this.sha256Hash,
  });
}

/// Coordinates an ordered failover chain of visual asset origins with per-origin negative caching.
/// A failure (404, timeout, invalid payload) on one origin never poisons the asset;
/// the resolver seamlessly falls through to the next origin in the chain.
class VisualAssetResolver {
  final List<VisualAssetOrigin> _origins;
  final http.Client _client;
  final Duration _defaultNegativeTtl;

  /// Per-origin negative cache: maps '$originId:$internalAssetName:${type.name}' to expiration DateTime.
  final Map<String, DateTime> _originNegativeCache = {};

  VisualAssetResolver({
    List<VisualAssetOrigin>? origins,
    http.Client? client,
    this._defaultNegativeTtl = const Duration(hours: 24),
  }) : _origins =
           origins ??
           [
             const ProjectAmberVisualAssetOrigin(),
             const EnkaVisualAssetOrigin(),
             const NanokaVisualAssetOrigin(),
           ],
       _client = client ?? http.Client();

  List<VisualAssetOrigin> get origins => List.unmodifiable(_origins);

  String _buildCacheKey(
    String originId,
    String internalAssetName,
    VisualAssetType type,
  ) => '$originId:$internalAssetName:${type.name}';

  /// Checks whether a specific origin is currently negatively cached for this asset.
  bool isOriginNegativelyCached(
    String originId,
    String internalAssetName,
    VisualAssetType type,
  ) {
    final key = _buildCacheKey(originId, internalAssetName, type);
    final expiry = _originNegativeCache[key];
    if (expiry == null) return false;
    if (DateTime.now().isAfter(expiry)) {
      _originNegativeCache.remove(key);
      return false;
    }
    return true;
  }

  /// Records a negative cache entry for a specific origin.
  void recordNegativeCache(
    String originId,
    String internalAssetName,
    VisualAssetType type, {
    Duration? ttl,
  }) {
    final key = _buildCacheKey(originId, internalAssetName, type);
    final effectiveTtl = ttl ?? _defaultNegativeTtl;
    _originNegativeCache[key] = DateTime.now().add(effectiveTtl);
  }

  /// Clears the negative cache (e.g. for manual retry or testing).
  void clearNegativeCache() {
    _originNegativeCache.clear();
  }

  /// Attempts to fetch the asset through the ordered failover chain of origins.
  /// Returns [DownloadedAssetResult] on first successful origin, or `null` if all fail.
  Future<DownloadedAssetResult?> fetchAsset({
    required String internalAssetName,
    required VisualAssetType type,
  }) async {
    for (final origin in _origins) {
      if (isOriginNegativelyCached(origin.originId, internalAssetName, type)) {
        continue;
      }

      final uri = origin.buildUri(
        internalAssetName: internalAssetName,
        type: type,
      );

      try {
        final response = await _client
            .get(uri)
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final contentType = response.headers['content-type'] ?? '';
          final bytes = response.bodyBytes;

          // Reject non-images (e.g. HTML error pages served with 200)
          if (!contentType.toLowerCase().contains('image/')) {
            recordNegativeCache(origin.originId, internalAssetName, type);
            continue;
          }

          // Reject oversized payloads (> 5MB)
          if (bytes.length > 5 * 1024 * 1024) {
            recordNegativeCache(origin.originId, internalAssetName, type);
            continue;
          }

          // Validate non-empty payload
          if (bytes.isEmpty) {
            recordNegativeCache(origin.originId, internalAssetName, type);
            continue;
          }

          final hash = sha256.convert(bytes).toString();

          return DownloadedAssetResult(
            originId: origin.originId,
            remoteUri: uri,
            bytes: bytes,
            contentType: contentType,
            sha256Hash: hash,
          );
        } else {
          // HTTP error on this origin (e.g. 404, 500) -> negative cache this origin, fail over to next
          recordNegativeCache(origin.originId, internalAssetName, type);
        }
      } catch (_) {
        // Network timeout / connection error on this origin -> negative cache this origin, fail over
        recordNegativeCache(origin.originId, internalAssetName, type);
      }
    }

    return null;
  }
}
