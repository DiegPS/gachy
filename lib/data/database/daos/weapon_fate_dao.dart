import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/weapon_fate_states_table.dart';

part 'weapon_fate_dao.g.dart';

@DriftAccessor(tables: [WeaponFateStatesTable])
class WeaponFateDao extends DatabaseAccessor<AppDatabase>
    with _$WeaponFateDaoMixin {
  WeaponFateDao(super.db);

  Future<WeaponFateStateEntry?> getState(String accountId, String bannerId) =>
      (select(weaponFateStatesTable)..where(
            (table) =>
                table.accountId.equals(accountId) &
                table.bannerId.equals(bannerId),
          ))
          .getSingleOrNull();

  Future<void> saveState(WeaponFateStatesTableCompanion state) =>
      into(weaponFateStatesTable).insertOnConflictUpdate(state);

  Future<void> clearState(String accountId, String bannerId) =>
      (delete(weaponFateStatesTable)..where(
            (table) =>
                table.accountId.equals(accountId) &
                table.bannerId.equals(bannerId),
          ))
          .go();
}
