import '../../../domain/models/wish.dart';
import 'visual_asset_type.dart';

/// Represents a validated, provider-independent binding between a canonical item ID
/// and its internal game engine asset identifier (e.g. UI_AvatarIcon_Furina).
class GameAssetBinding {
  /// Canonical Genshin item ID (e.g. '10000089'). Must always be a non-empty string.
  final String canonicalItemId;

  /// Internal engine asset identifier (e.g. 'UI_AvatarIcon_Furina', 'UI_EquipIcon_Claymore_Troupe').
  final String internalAssetName;

  /// Type of item (character or weapon).
  final WishItemType itemType;

  /// In-game rarity (1 to 5 stars).
  final int rarity;

  /// Source of this binding (e.g. 'enka_asset_index', 'cached_override', 'fallback_derivation').
  final String sourceProvider;

  /// Optional revision or version tag of the index source.
  final String? sourceRevision;

  const GameAssetBinding({
    required this.canonicalItemId,
    required this.internalAssetName,
    required this.itemType,
    this.rarity = 5,
    this.sourceProvider = 'enka_asset_index',
    this.sourceRevision,
  }) : assert(canonicalItemId.length > 0, 'canonicalItemId must not be empty');

  Map<String, dynamic> toJson() => {
    'canonicalItemId': canonicalItemId,
    'internalAssetName': internalAssetName,
    'itemType': itemType.name,
    'rarity': rarity,
    'sourceProvider': sourceProvider,
    if (sourceRevision != null) 'sourceRevision': sourceRevision,
  };

  factory GameAssetBinding.fromJson(Map<String, dynamic> json) {
    final rawType = json['itemType'] as String?;
    final itemType = WishItemType.values.firstWhere(
      (t) => t.name.toLowerCase() == rawType?.toLowerCase(),
      orElse: () => WishItemType.character,
    );

    return GameAssetBinding(
      canonicalItemId: json['canonicalItemId'] as String,
      internalAssetName: json['internalAssetName'] as String,
      itemType: itemType,
      rarity: json['rarity'] as int? ?? 5,
      sourceProvider: json['sourceProvider'] as String? ?? 'enka_asset_index',
      sourceRevision: json['sourceRevision'] as String?,
    );
  }

  /// Returns the specific internal engine asset identifier for the given [type].
  ///
  /// Examples:
  /// - Character UI_AvatarIcon_Mavuika:
  ///   - icon -> UI_AvatarIcon_Mavuika
  ///   - gachaIcon -> UI_Gacha_AvatarImg_Mavuika
  ///   - card -> UI_AvatarIcon_Mavuika_Card
  /// - Weapon UI_EquipIcon_Pole_Homa:
  ///   - icon -> UI_EquipIcon_Pole_Homa
  ///   - gachaIcon -> UI_Gacha_EquipIcon_Pole_Homa
  ///   - card -> UI_EquipIcon_Pole_Homa (weapons fall back to icon)
  String getAssetNameFor(VisualAssetType type) {
    switch (type) {
      case VisualAssetType.icon:
        return internalAssetName;
      case VisualAssetType.gachaIcon:
        if (internalAssetName.startsWith('UI_AvatarIcon_')) {
          final suffix = internalAssetName.substring('UI_AvatarIcon_'.length);
          return 'UI_Gacha_AvatarImg_$suffix';
        } else if (internalAssetName.startsWith('UI_EquipIcon_')) {
          final suffix = internalAssetName.substring('UI_EquipIcon_'.length);
          return 'UI_Gacha_EquipIcon_$suffix';
        }
        return internalAssetName;
      case VisualAssetType.card:
        if (internalAssetName.startsWith('UI_AvatarIcon_')) {
          return '${internalAssetName}_Card';
        }
        return internalAssetName;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameAssetBinding &&
          runtimeType == other.runtimeType &&
          canonicalItemId == other.canonicalItemId &&
          internalAssetName == other.internalAssetName &&
          itemType == other.itemType &&
          rarity == other.rarity &&
          sourceProvider == other.sourceProvider &&
          sourceRevision == other.sourceRevision;

  @override
  int get hashCode => Object.hash(
    canonicalItemId,
    internalAssetName,
    itemType,
    rarity,
    sourceProvider,
    sourceRevision,
  );

  @override
  String toString() =>
      'GameAssetBinding($canonicalItemId -> $internalAssetName, $itemType, $rarity★, $sourceProvider)';
}
