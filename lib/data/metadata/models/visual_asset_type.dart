/// Types of visual assets supported by the visual metadata system.
enum VisualAssetType {
  /// Square avatar icon for characters and weapon icons (e.g. UI_AvatarIcon_*, UI_EquipIcon_*)
  icon,

  /// Full gacha splash art for banners / wish history
  gachaIcon,

  /// Character or weapon card art
  card;

  String get defaultExtension {
    switch (this) {
      case VisualAssetType.icon:
        return 'png';
      case VisualAssetType.gachaIcon:
        return 'png';
      case VisualAssetType.card:
        return 'png';
    }
  }
}
