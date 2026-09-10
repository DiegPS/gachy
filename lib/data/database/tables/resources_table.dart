import 'package:drift/drift.dart';

@DataClassName('ResourceEntry')
class ResourcesTable extends Table {
  @override
  String get tableName => 'resources';

  /// Primary key referencing the owning account
  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  IntColumn get primogems => integer().withDefault(const Constant(0))();

  IntColumn get intertwinedFates => integer().withDefault(const Constant(0))();

  IntColumn get acquaintFates => integer().withDefault(const Constant(0))();

  IntColumn get starglitter => integer().withDefault(const Constant(0))();

  IntColumn get genesisCrystals => integer().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {accountId};
}
