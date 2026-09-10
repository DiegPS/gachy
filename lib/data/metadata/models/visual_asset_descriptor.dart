import 'visual_asset_type.dart';

/// Legacy alias for VisualAssetType
typedef AssetImageType = VisualAssetType;

/// Describes a visual asset referencing an internal game engine asset identifier (UI_*).
class VisualAssetDescriptor {
  final String canonicalItemId;
  final String internalAssetName;
  final VisualAssetType assetType;
  final Uri? remoteUri;
  final String originId;

  const VisualAssetDescriptor({
    required this.canonicalItemId,
    required this.internalAssetName,
    required this.assetType,
    this.remoteUri,
    this.originId = 'enka',
  });

  /// Compatibility getter for provider identifier
  String get provider => originId;

  /// Compatibility getter for provider-specific item identifier
  String get providerId => internalAssetName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisualAssetDescriptor &&
          runtimeType == other.runtimeType &&
          canonicalItemId == other.canonicalItemId &&
          internalAssetName == other.internalAssetName &&
          assetType == other.assetType &&
          remoteUri == other.remoteUri &&
          originId == other.originId;

  @override
  int get hashCode => Object.hash(
    canonicalItemId,
    internalAssetName,
    assetType,
    remoteUri,
    originId,
  );

  @override
  String toString() =>
      'VisualAssetDescriptor(id: $canonicalItemId, asset: $internalAssetName, type: $assetType, origin: $originId)';
}
