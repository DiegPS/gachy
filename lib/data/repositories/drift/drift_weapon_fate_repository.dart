import 'package:drift/drift.dart';

import '../../../domain/models/weapon_fate_state.dart';
import '../../../domain/repositories/weapon_fate_repository.dart';
import '../../database/app_database.dart';

class DriftWeaponFateRepository implements WeaponFateRepository {
  final AppDatabase _database;

  DriftWeaponFateRepository(this._database);

  @override
  Future<WeaponFateState?> getState({
    required String accountId,
    required String bannerId,
  }) async {
    final entry = await _database.weaponFateDao.getState(accountId, bannerId);
    if (entry == null) return null;
    return WeaponFateState(
      accountId: entry.accountId,
      bannerId: entry.bannerId,
      fatePoints: entry.fatePoints,
      selectedWeaponItemId: entry.selectedWeaponItemId,
      updatedAt: entry.updatedAt,
    );
  }

  @override
  Future<void> saveState(WeaponFateState state) =>
      _database.weaponFateDao.saveState(
        WeaponFateStatesTableCompanion(
          accountId: Value(state.accountId),
          bannerId: Value(state.bannerId),
          fatePoints: Value(state.fatePoints.clamp(0, 1)),
          selectedWeaponItemId: Value(state.selectedWeaponItemId),
          updatedAt: Value(state.updatedAt.toUtc()),
        ),
      );

  @override
  Future<void> clearState({
    required String accountId,
    required String bannerId,
  }) => _database.weaponFateDao.clearState(accountId, bannerId);
}
