import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/import_sessions_table.dart';

part 'import_session_dao.g.dart';

@DriftAccessor(tables: [ImportSessionsTable])
class ImportSessionDao extends DatabaseAccessor<AppDatabase>
    with _$ImportSessionDaoMixin {
  ImportSessionDao(super.db);

  Future<List<ImportSessionEntry>> getSessionsForAccount(String accountId) {
    return (select(importSessionsTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }

  Future<void> insertSession(ImportSessionsTableCompanion companion) =>
      into(importSessionsTable).insert(companion);

  Future<void> updateSession(ImportSessionsTableCompanion companion) =>
      update(importSessionsTable).replace(companion);
}
