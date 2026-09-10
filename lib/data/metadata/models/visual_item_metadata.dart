import '../../../domain/models/wish.dart';
import 'visual_asset_descriptor.dart';

class VisualItemMetadata {
  final String canonicalItemId;
  final String internalAssetName;
  final String englishName;
  final WishItemType itemType;
  final int rarity;
  final VisualAssetDescriptor? iconAsset;
  final VisualAssetDescriptor? cardAsset;
  final VisualAssetDescriptor? gachaAsset;
  final String? element;
  final String? weaponType;
  final String sourceProvider;

  const VisualItemMetadata({
    required this.canonicalItemId,
    required this.internalAssetName,
    required this.englishName,
    required this.itemType,
    required this.rarity,
    this.iconAsset,
    this.cardAsset,
    this.gachaAsset,
    this.element,
    this.weaponType,
    this.sourceProvider = 'enka_asset_index',
  });

  /// Compatibility getter for providerId
  String get providerId => internalAssetName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisualItemMetadata &&
          runtimeType == other.runtimeType &&
          canonicalItemId == other.canonicalItemId &&
          internalAssetName == other.internalAssetName &&
          englishName == other.englishName &&
          itemType == other.itemType &&
          rarity == other.rarity &&
          iconAsset == other.iconAsset &&
          cardAsset == other.cardAsset &&
          element == other.element &&
          weaponType == other.weaponType &&
          sourceProvider == other.sourceProvider;

  @override
  int get hashCode => Object.hash(
    canonicalItemId,
    internalAssetName,
    englishName,
    itemType,
    rarity,
    iconAsset,
    cardAsset,
    element,
    weaponType,
    sourceProvider,
  );

  @override
  String toString() =>
      'VisualItemMetadata(id: $canonicalItemId, asset: $internalAssetName, name: $englishName, rarity: $rarity)';
}
