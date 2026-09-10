import 'package:drift/drift.dart';

@DataClassName('WeaponFateStateEntry')
class WeaponFateStatesTable extends Table {
  @override
  String get tableName => 'weapon_fate_states';

  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();
  TextColumn get bannerId => text()();
  IntColumn get fatePoints => integer()();
  TextColumn get selectedWeaponItemId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {accountId, bannerId};
}
