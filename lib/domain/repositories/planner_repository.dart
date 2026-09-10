import '../models/planner_target.dart';
import '../models/resource_state.dart';
import '../models/income_source.dart';

abstract interface class PlannerRepository {
  Future<List<PlannerTarget>> getTargets(String accountId);

  Stream<List<PlannerTarget>> watchTargets(String accountId);

  Future<void> saveTarget(PlannerTarget target);

  Future<void> deleteTarget(String targetId);

  Future<void> reorderTargets(String accountId, List<String> targetIds);

  Future<ResourceState> getResourceState(String accountId);

  Future<void> saveResourceState(String accountId, ResourceState resources);

  Future<List<IncomeSource>> getIncomeSources(String accountId);

  Stream<List<IncomeSource>> watchIncomeSources(String accountId);

  Future<void> saveIncomeSource(String accountId, IncomeSource source);

  Future<void> deleteIncomeSource(String sourceId);
}
