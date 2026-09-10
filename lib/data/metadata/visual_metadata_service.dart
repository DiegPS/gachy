import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/wish.dart';
import '../reference/banner_catalog.dart';
import '../reference/reference_data_service.dart';
import 'cache/disk_visual_asset_cache.dart';
import 'cache/visual_asset_cache.dart';
import 'index/enka_asset_index_provider.dart';
import 'index/game_asset_index_provider.dart';
import 'models/visual_asset_descriptor.dart';
import 'models/visual_asset_type.dart';
import 'models/visual_item_metadata.dart';
import 'resolver/visual_asset_resolver.dart';

final visualMetadataServiceProvider = Provider<VisualMetadataService>((ref) {
  final refService = ref.watch(referenceDataServiceProvider);
  return VisualMetadataService(referenceDataService: refService);
});

enum VisualIndexRefreshStatus { idle, refreshing, current, failed }

class VisualIndexRefreshState {
  final VisualIndexRefreshStatus status;
  final DateTime? lastSuccessfulRefresh;
  final int entryCount;
  final String? errorMessage;

  const VisualIndexRefreshState({
    this.status = VisualIndexRefreshStatus.idle,
    this.lastSuccessfulRefresh,
    this.entryCount = 0,
    this.errorMessage,
  });
}

final visualIndexRefreshProvider =
    NotifierProvider<VisualIndexRefreshNotifier, VisualIndexRefreshState>(
      VisualIndexRefreshNotifier.new,
    );

class VisualIndexRefreshNotifier extends Notifier<VisualIndexRefreshState> {
  @override
  VisualIndexRefreshState build() {
    Future.microtask(refresh);
    return const VisualIndexRefreshState();
  }

  Future<void> refresh({bool force = false}) async {
    state = VisualIndexRefreshState(
      status: VisualIndexRefreshStatus.refreshing,
      lastSuccessfulRefresh: state.lastSuccessfulRefresh,
      entryCount: state.entryCount,
    );
    final service = ref.read(visualMetadataServiceProvider);
    await service.refreshAssetIndex(force: force);
    final provider = service.indexProvider;
    if (provider is EnkaAssetIndexProvider) {
      final error = provider.lastRefreshError;
      state = VisualIndexRefreshState(
        status: error == null
            ? VisualIndexRefreshStatus.current
            : VisualIndexRefreshStatus.failed,
        lastSuccessfulRefresh: provider.lastRefreshedAt,
        entryCount: provider.entryCount,
        errorMessage: error,
      );
    } else {
      state = const VisualIndexRefreshState(
        status: VisualIndexRefreshStatus.current,
      );
    }
  }
}

/// High-level coordinator for game visual assets.
/// Connects the reference index (Enka), multi-origin failover resolver (Nanoka -> Project Amber -> Enka),
/// and the local-first disk asset cache.
class VisualMetadataService {
  final GameAssetIndexProvider _indexProvider;
  final VisualAssetResolver _resolver;
  final VisualAssetCache _cache;
  final ReferenceDataService? referenceDataService;
  final Map<String, VisualItemMetadata?> _metadataMemoryCache = {};

  VisualMetadataService({
    GameAssetIndexProvider? indexProvider,
    VisualAssetResolver? resolver,
    VisualAssetCache? cache,
    this.referenceDataService,
  }) : _indexProvider = indexProvider ?? EnkaAssetIndexProvider(),
       _resolver = resolver ?? VisualAssetResolver(),
       _cache = cache ?? DiskVisualAssetCache();

  GameAssetIndexProvider get indexProvider => _indexProvider;
  VisualAssetResolver get resolver => _resolver;
  VisualAssetCache get cache => _cache;

  /// Triggers a background refresh of the reference asset index from the remote source.
  /// If new entries exist, they are additively merged and atomically saved to disk.
  Future<bool> refreshAssetIndex({bool force = false}) async {
    final refreshed = await _indexProvider.refreshCurrentIndex(force: force);
    if (refreshed) {
      _metadataMemoryCache.clear();
    }
    return refreshed;
  }

  Future<void> clearAssetCache() async {
    _metadataMemoryCache.clear();
    _cache.clearNegativeCache();
    final cache = _cache;
    if (cache is DiskVisualAssetCache) await cache.clearAllFiles();
  }

  /// Resolves metadata and asset descriptors for a canonical item ID with memory caching.
  /// Resolves metadata and asset descriptors for a canonical item ID with memory caching.
  Future<VisualItemMetadata?> resolveMetadata(
    String canonicalItemId, {
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  }) async {
    var cleanId = canonicalItemId.trim();
    if (cleanId.isEmpty) return null;

    if (int.tryParse(cleanId) == null) {
      final candidateName = fallbackName?.trim() ?? cleanId;
      if (referenceDataService != null) {
        try {
          final identity = await referenceDataService!.resolveIdentity(
            itemName: candidateName,
          );
          if (identity.canonicalItemId != null &&
              identity.canonicalItemId!.isNotEmpty) {
            cleanId = identity.canonicalItemId!;
          }
        } catch (_) {}
      }
      if (int.tryParse(cleanId) == null) {
        final catalogId = BannerCatalog.findItemId(candidateName);
        if (catalogId != null && catalogId.isNotEmpty) {
          cleanId = catalogId;
        }
      }
    }

    if (_metadataMemoryCache.containsKey(cleanId)) {
      return _metadataMemoryCache[cleanId];
    }

    final binding = await _indexProvider.getBinding(
      cleanId,
      fallbackName: fallbackName,
      itemType: itemType,
      rarity: rarity,
    );

    if (binding == null) {
      _metadataMemoryCache[cleanId] = null;
      return null;
    }

    final metadata = VisualItemMetadata(
      canonicalItemId: binding.canonicalItemId,
      internalAssetName: binding.internalAssetName,
      englishName: fallbackName ?? binding.internalAssetName,
      itemType: binding.itemType,
      rarity: binding.rarity,
      sourceProvider: binding.sourceProvider,
      iconAsset: VisualAssetDescriptor(
        canonicalItemId: binding.canonicalItemId,
        internalAssetName: binding.getAssetNameFor(VisualAssetType.icon),
        assetType: VisualAssetType.icon,
      ),
      gachaAsset: VisualAssetDescriptor(
        canonicalItemId: binding.canonicalItemId,
        internalAssetName: binding.getAssetNameFor(VisualAssetType.gachaIcon),
        assetType: VisualAssetType.gachaIcon,
      ),
      cardAsset: VisualAssetDescriptor(
        canonicalItemId: binding.canonicalItemId,
        internalAssetName: binding.getAssetNameFor(VisualAssetType.card),
        assetType: VisualAssetType.card,
      ),
    );

    _metadataMemoryCache[cleanId] = metadata;
    return metadata;
  }

  /// Resolves the local image file for an asset descriptor.
  Future<File?> getAssetFile(VisualAssetDescriptor descriptor) async {
    return _cache.resolve(descriptor);
  }

  /// High-level method: takes canonicalItemId and/or fallbackName and resolves the asset file
  /// for the requested [VisualAssetType] (icon, gachaIcon / splash, card).
  ///
  /// Follows the strict order:
  /// 1. Canonical ID resolution (ReferenceDataService / BannerCatalog)
  /// 2. Negative cache guard (fast abort if known unavailable)
  /// 3. Offline disk cache hit (instant return, zero network)
  /// 4. Index binding resolution (canonical item ID -> UI_* identifier)
  /// 5. Origin failover chain (Project Amber -> Enka -> Nanoka)
  /// 6. Atomic write to local disk cache with companion metadata
  /// 7. Returns null if unavailable, triggering elegant procedural fallback in UI.
  Future<File?> resolveAssetFile({
    String? canonicalItemId,
    String? fallbackName,
    required VisualAssetType type,
    WishItemType? itemType,
    int? rarity,
  }) async {
    // 0. Canonical ID Resolution:
    // If canonicalItemId is missing or non-numeric, resolve canonical numeric ID via ReferenceDataService / BannerCatalog
    String? resolvedId =
        (canonicalItemId != null && canonicalItemId.trim().isNotEmpty)
        ? canonicalItemId.trim()
        : null;

    if (resolvedId == null || int.tryParse(resolvedId) == null) {
      final candidateName = fallbackName?.trim() ?? (resolvedId ?? '');
      if (candidateName.isNotEmpty) {
        if (referenceDataService != null) {
          try {
            // Visual widgets can request an asset before Overview's background
            // reference initialization completes. Legacy wishes often have a
            // localized name but no item_id, so guarantee that the verified
            // cross-locale index is ready before resolving the name.
            await referenceDataService!.ensureCrossLocaleIndexLoaded();
            final identity = await referenceDataService!.resolveIdentity(
              itemName: candidateName,
            );
            if (identity.canonicalItemId != null &&
                identity.canonicalItemId!.isNotEmpty) {
              resolvedId = identity.canonicalItemId;
            }
          } catch (_) {}
        }
        if (resolvedId == null || int.tryParse(resolvedId) == null) {
          final catalogId = BannerCatalog.findItemId(candidateName);
          if (catalogId != null && catalogId.isNotEmpty) {
            resolvedId = catalogId;
          }
        }
      }
    }

    final effectiveId = resolvedId ?? (fallbackName?.trim() ?? '');
    if (effectiveId.isEmpty) return null;

    // Invalidate negative cache if we now know this corresponds to a valid canonical ID
    if (resolvedId != null) {
      _cache.clearNegativeCacheFor(resolvedId, type);
      if (fallbackName != null && fallbackName.trim().isNotEmpty) {
        _cache.clearNegativeCacheFor(fallbackName.trim(), type);
      }
    }

    // 1. Negative cache guard
    if (_cache.isNegativelyCached(effectiveId, type)) {
      return null;
    }

    // 2. Offline disk cache check (instant return without network)
    final cached = await _cache.getCachedFile(
      canonicalItemId: effectiveId,
      type: type,
      itemType: itemType,
    );
    if (cached != null) {
      return cached;
    }

    // 3. Resolve index binding
    final binding = await _indexProvider.getBinding(
      effectiveId,
      fallbackName: fallbackName,
      itemType: itemType,
      rarity: rarity,
    );

    if (binding == null) {
      _cache.recordNegativeCache(effectiveId, type);
      return null;
    }

    // Get the exact engine asset name for the specific asset type (e.g. UI_Gacha_AvatarImg_*, UI_AvatarIcon_*_Card)
    final assetNameForType = binding.getAssetNameFor(type);

    // 4. Download through origin failover chain
    final downloaded = await _resolver.fetchAsset(
      internalAssetName: assetNameForType,
      type: type,
    );

    if (downloaded == null) {
      _cache.recordNegativeCache(effectiveId, type);
      return null;
    }

    // 5. Store atomically in disk cache
    return _cache.storeAsset(
      canonicalItemId: binding.canonicalItemId,
      internalAssetName: assetNameForType,
      type: type,
      bytes: downloaded.bytes,
      contentType: downloaded.contentType,
      originId: downloaded.originId,
      remoteUri: downloaded.remoteUri,
      itemType: binding.itemType,
    );
  }

  /// Convenience wrapper for standard square icon.
  Future<File?> resolveIconFile({
    String? canonicalItemId,
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  }) => resolveAssetFile(
    canonicalItemId: canonicalItemId,
    fallbackName: fallbackName,
    type: VisualAssetType.icon,
    itemType: itemType,
    rarity: rarity,
  );

  /// Convenience wrapper for full Gacha Splash Art.
  Future<File?> resolveSplashFile({
    String? canonicalItemId,
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  }) => resolveAssetFile(
    canonicalItemId: canonicalItemId,
    fallbackName: fallbackName,
    type: VisualAssetType.gachaIcon,
    itemType: itemType,
    rarity: rarity,
  );

  /// Convenience wrapper for vertical Character Card Art.
  Future<File?> resolveCardFile({
    String? canonicalItemId,
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  }) => resolveAssetFile(
    canonicalItemId: canonicalItemId,
    fallbackName: fallbackName,
    type: VisualAssetType.card,
    itemType: itemType,
    rarity: rarity,
  );
}
