import 'package:drift/drift.dart';

@DataClassName('ImportSessionEntry')
class ImportSessionsTable extends Table {
  @override
  String get tableName => 'import_sessions';

  TextColumn get id => text()();

  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  /// Source of the import ('automatic', 'uigf', 'paimon_backup', 'manual', 'app_backup')
  TextColumn get source => text()();

  /// Language code of the import source if known (e.g. 'es', 'en')
  TextColumn get sourceLang => text().nullable()();

  DateTimeColumn get startedAt => dateTime()();

  DateTimeColumn get completedAt => dateTime().nullable()();

  IntColumn get recordsDetected => integer().withDefault(const Constant(0))();

  IntColumn get recordsAdded => integer().withDefault(const Constant(0))();

  IntColumn get duplicates => integer().withDefault(const Constant(0))();

  IntColumn get conflicts => integer().withDefault(const Constant(0))();

  TextColumn get status => text().withDefault(const Constant('completed'))();

  TextColumn get errorSummary => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
