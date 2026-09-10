import 'package:drift/drift.dart';

@DataClassName('BackupRecordEntry')
class BackupRecordsTable extends Table {
  @override
  String get tableName => 'backup_records';

  TextColumn get id => text()();

  DateTimeColumn get timestamp => dateTime()();

  /// 'auto_snapshot', 'before_import', 'after_import', 'before_restore',
  /// 'manual', 'cloud'
  TextColumn get type => text()();

  IntColumn get accountsCount => integer().withDefault(const Constant(0))();

  IntColumn get wishesCount => integer().withDefault(const Constant(0))();

  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();

  TextColumn get note => text().nullable()();

  TextColumn get filePath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
