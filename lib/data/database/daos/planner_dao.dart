import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/planner_targets_table.dart';
import '../tables/income_sources_table.dart';

part 'planner_dao.g.dart';

@DriftAccessor(tables: [PlannerTargetsTable, IncomeSourcesTable])
class PlannerDao extends DatabaseAccessor<AppDatabase> with _$PlannerDaoMixin {
  PlannerDao(super.db);

  Future<List<PlannerTargetEntry>> getTargets(String accountId) {
    return (select(plannerTargetsTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
  }

  Stream<List<PlannerTargetEntry>> watchTargets(String accountId) {
    return (select(plannerTargetsTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .watch();
  }

  Future<void> saveTarget(PlannerTargetsTableCompanion companion) =>
      into(plannerTargetsTable).insertOnConflictUpdate(companion);

  Future<void> deleteTarget(String targetId) =>
      (delete(plannerTargetsTable)..where((t) => t.id.equals(targetId))).go();

  Future<void> reorderTargets(String accountId, List<String> targetIds) {
    return transaction(() async {
      for (int i = 0; i < targetIds.length; i++) {
        await (update(
          plannerTargetsTable,
        )..where((t) => t.id.equals(targetIds[i]))).write(
          PlannerTargetsTableCompanion(
            orderIndex: Value(i),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }
    });
  }

  Future<List<IncomeSourceEntry>> getIncomeSources(String accountId) {
    return (select(incomeSourcesTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Stream<List<IncomeSourceEntry>> watchIncomeSources(String accountId) {
    return (select(incomeSourcesTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<void> saveIncomeSource(IncomeSourcesTableCompanion companion) =>
      into(incomeSourcesTable).insertOnConflictUpdate(companion);

  Future<void> deleteIncomeSource(String sourceId) =>
      (delete(incomeSourcesTable)..where((t) => t.id.equals(sourceId))).go();
}
