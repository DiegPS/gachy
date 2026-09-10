import '../../../domain/models/wish.dart';
import '../models/game_asset_binding.dart';

/// Contract for providers that index Genshin canonical item IDs to internal UI_* game asset identifiers.
/// Implementations must rely strictly on public static reference dictionaries, with ZERO user/profile queries.
abstract interface class GameAssetIndexProvider {
  /// Initializes the provider by loading the embedded reference baseline and any local disk cache.
  Future<void> initialize();

  /// Resolves the GameAssetBinding for a given canonical item ID.
  /// Returns null if the item is unindexed in both remote/cached and embedded references.
  /// Does NOT fabricate internal asset names from [fallbackName].
  Future<GameAssetBinding?> getBinding(
    String canonicalItemId, {
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  });

  /// Check if a canonical item ID is known to the index.
  bool contains(String canonicalItemId);

  /// Dynamically refreshes current reference mappings from the remote source.
  /// If remote entries exist, they are additively merged and atomically saved to disk cache.
  /// If the remote source is unavailable, existing cached & embedded entries remain 100% intact.
  Future<bool> refreshCurrentIndex({bool force = false});
}
