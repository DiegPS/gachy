import 'package:drift/drift.dart';

@DataClassName('IncomeSourceEntry')
@TableIndex(name: 'income_account_idx', columns: {#accountId})
class IncomeSourcesTable extends Table {
  @override
  String get tableName => 'income_sources';

  TextColumn get id => text()();

  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  TextColumn get name => text()();

  IntColumn get amount => integer()();

  /// 'daily', 'per_patch', 'one_time'
  TextColumn get frequency => text()();

  DateTimeColumn get startDate => dateTime()();

  DateTimeColumn get endDate => dateTime()();

  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  TextColumn get category => text().withDefault(const Constant('General'))();

  /// 'fixed_manual', 'recurring_user_enabled', 'estimated'
  TextColumn get confidence =>
      text().withDefault(const Constant('recurring_user_enabled'))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
