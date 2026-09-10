import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/ugc_records_table.dart';

part 'ugc_record_dao.g.dart';

@DriftAccessor(tables: [UgcRecordsTable])
class UgcRecordDao extends DatabaseAccessor<AppDatabase>
    with _$UgcRecordDaoMixin {
  UgcRecordDao(super.db);

  Future<List<UgcRecordEntry>> getRecordsForUid(String uid) {
    return (select(ugcRecordsTable)
          ..where((t) => t.uid.equals(uid))
          ..orderBy([(t) => OrderingTerm.asc(t.timeUtc)]))
        .get();
  }

  Future<List<UgcRecordEntry>> getAllRecords() {
    return (select(
      ugcRecordsTable,
    )..orderBy([(t) => OrderingTerm.asc(t.timeUtc)])).get();
  }

  Future<int> insertOrIgnoreRecords(
    List<UgcRecordsTableCompanion> records,
  ) async {
    if (records.isEmpty) return 0;
    final countBefore = await ugcRecordsTable.count().getSingle();
    await batch((b) {
      b.insertAll(ugcRecordsTable, records, mode: InsertMode.insertOrIgnore);
    });
    final countAfter = await ugcRecordsTable.count().getSingle();
    return countAfter - countBefore;
  }

  Future<void> clearForUid(String uid) {
    return (delete(ugcRecordsTable)..where((t) => t.uid.equals(uid))).go();
  }
}
