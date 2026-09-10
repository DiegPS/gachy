import '../../../domain/models/income_source.dart';
import '../../../domain/models/planner_target.dart';
import '../../../domain/models/resource_state.dart';
import '../../../domain/repositories/planner_repository.dart';
import '../../database/app_database.dart';
import '../../database/mappers/database_mappers.dart';

class DriftPlannerRepository implements PlannerRepository {
  final AppDatabase _db;

  DriftPlannerRepository(this._db);

  @override
  Future<List<PlannerTarget>> getTargets(String accountId) async {
    final entries = await _db.plannerDao.getTargets(accountId);
    return entries.map((e) => e.toDomain()).toList();
  }

  @override
  Stream<List<PlannerTarget>> watchTargets(String accountId) {
    return _db.plannerDao.watchTargets(accountId).map((entries) {
      return entries.map((e) => e.toDomain()).toList();
    });
  }

  @override
  Future<void> saveTarget(PlannerTarget target) async {
    await _db.plannerDao.saveTarget(target.toCompanion());
  }

  @override
  Future<void> deleteTarget(String targetId) async {
    await _db.plannerDao.deleteTarget(targetId);
  }

  @override
  Future<void> reorderTargets(String accountId, List<String> targetIds) async {
    await _db.plannerDao.reorderTargets(accountId, targetIds);
  }

  @override
  Future<ResourceState> getResourceState(String accountId) async {
    final entry = await _db.resourceDao.getResources(accountId);
    return entry?.toDomain() ?? const ResourceState();
  }

  @override
  Future<void> saveResourceState(
    String accountId,
    ResourceState resources,
  ) async {
    await _db.resourceDao.saveResources(resources.toCompanion(accountId));
  }

  @override
  Future<List<IncomeSource>> getIncomeSources(String accountId) async {
    final entries = await _db.plannerDao.getIncomeSources(accountId);
    return entries.map((e) => e.toDomain()).toList();
  }

  @override
  Stream<List<IncomeSource>> watchIncomeSources(String accountId) {
    return _db.plannerDao.watchIncomeSources(accountId).map((entries) {
      return entries.map((e) => e.toDomain()).toList();
    });
  }

  @override
  Future<void> saveIncomeSource(String accountId, IncomeSource source) async {
    await _db.plannerDao.saveIncomeSource(source.toCompanion(accountId));
  }

  @override
  Future<void> deleteIncomeSource(String sourceId) async {
    await _db.plannerDao.deleteIncomeSource(sourceId);
  }
}
