import 'dart:io';
import 'dart:typed_data';

import '../../../domain/models/wish.dart';
import '../models/visual_asset_descriptor.dart';
import '../models/visual_asset_type.dart';

abstract interface class VisualAssetCache {
  /// Checks if an asset already exists on local disk and is non-empty.
  Future<File?> getCachedFile({
    required String canonicalItemId,
    required VisualAssetType type,
    WishItemType? itemType,
  });

  /// Atomically stores asset bytes to local disk cache with companion metadata.
  Future<File?> storeAsset({
    required String canonicalItemId,
    required String internalAssetName,
    required VisualAssetType type,
    required Uint8List bytes,
    required String contentType,
    required String originId,
    required Uri remoteUri,
    WishItemType? itemType,
  });

  /// Resolves an asset descriptor to a local file, checking cache or downloading.
  Future<File?> resolve(VisualAssetDescriptor asset);

  /// Checks if a canonical item ID is currently in negative cache.
  bool isNegativelyCached(String canonicalItemId, VisualAssetType type);

  /// Records a negative cache entry with a TTL for an unavailable asset.
  void recordNegativeCache(
    String canonicalItemId,
    VisualAssetType type, {
    Duration? ttl,
  });

  /// Clears in-memory negative cache.
  void clearNegativeCache();

  /// Invalidates negative cache entries for a specific canonical item ID or name.
  void clearNegativeCacheFor(String canonicalItemId, [VisualAssetType? type]);
}
