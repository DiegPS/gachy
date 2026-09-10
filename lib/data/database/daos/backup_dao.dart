import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/backup_records_table.dart';

part 'backup_dao.g.dart';

@DriftAccessor(tables: [BackupRecordsTable])
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.db);

  Future<List<BackupRecordEntry>> getSnapshots() {
    return (select(backupRecordsTable)..orderBy([
          (t) => OrderingTerm.desc(t.timestamp),
          // SQLite DateTime precision can make rapid snapshots share the same
          // timestamp. The microsecond-based id keeps retention deterministic.
          (t) => OrderingTerm.desc(t.id),
        ]))
        .get();
  }

  Future<void> insertSnapshot(BackupRecordsTableCompanion companion) =>
      into(backupRecordsTable).insert(companion);

  Future<BackupRecordEntry?> getSnapshot(String id) => (select(
    backupRecordsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> deleteSnapshot(String id) =>
      (delete(backupRecordsTable)..where((t) => t.id.equals(id))).go();
}
