// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planner_dao.dart';

// ignore_for_file: type=lint
mixin _$PlannerDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlannerTargetsTableTable get plannerTargetsTable =>
      attachedDatabase.plannerTargetsTable;
  $IncomeSourcesTableTable get incomeSourcesTable =>
      attachedDatabase.incomeSourcesTable;
  PlannerDaoManager get managers => PlannerDaoManager(this);
}

class PlannerDaoManager {
  final _$PlannerDaoMixin _db;
  PlannerDaoManager(this._db);
  $$PlannerTargetsTableTableTableManager get plannerTargetsTable =>
      $$PlannerTargetsTableTableTableManager(
        _db.attachedDatabase,
        _db.plannerTargetsTable,
      );
  $$IncomeSourcesTableTableTableManager get incomeSourcesTable =>
      $$IncomeSourcesTableTableTableManager(
        _db.attachedDatabase,
        _db.incomeSourcesTable,
      );
}
