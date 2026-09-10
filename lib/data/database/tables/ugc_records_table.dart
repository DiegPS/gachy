import 'package:drift/drift.dart';

/// Isolated SQLite storage for Miliastra Wonderland / UGC records (`hk4e_ugc`).
/// Completely segregated from normal Wishes table to prevent contaminating
/// pity counters, guarantees, and statistics.
@DataClassName('UgcRecordEntry')
class UgcRecordsTable extends Table {
  @override
  String get tableName => 'ugc_records';

  TextColumn get id => text()(); // 1..19 digits external UGC ID
  TextColumn get uid => text()(); // Account UID
  TextColumn get scheduleId => text()();
  TextColumn get itemType => text()();
  TextColumn get itemId => text()();
  TextColumn get itemName => text()();
  TextColumn get rankType => text()();
  DateTimeColumn get timeUtc => dateTime()();
  TextColumn get originalLocalTime => text()();
  TextColumn get opGachaType => text()();
  IntColumn get timezone => integer()();
  TextColumn get lang => text().nullable()();
  TextColumn get rawExtensionsJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
