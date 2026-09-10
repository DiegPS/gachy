class WeaponFateState {
  final String accountId;
  final String bannerId;
  final int fatePoints;
  final String? selectedWeaponItemId;
  final DateTime updatedAt;

  const WeaponFateState({
    required this.accountId,
    required this.bannerId,
    required this.fatePoints,
    this.selectedWeaponItemId,
    required this.updatedAt,
  });
}
