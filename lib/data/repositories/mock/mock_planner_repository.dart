import 'dart:async';

import '../../../domain/models/planner_target.dart';
import '../../../domain/models/resource_state.dart';
import '../../../domain/models/income_source.dart';
import '../../../domain/repositories/planner_repository.dart';
import '../../mock_data.dart';

class MockPlannerRepository implements PlannerRepository {
  final List<PlannerTarget> _targets = List.from(MockData.initialTargets);
  ResourceState _resources = MockData.initialResources;
  final List<IncomeSource> _incomeSources = List.from(
    MockData.initialIncomeSources,
  );

  final _targetControllers = <String, StreamController<List<PlannerTarget>>>{};
  final _incomeControllers = <String, StreamController<List<IncomeSource>>>{};

  StreamController<List<PlannerTarget>> _getTargetController(String accountId) {
    return _targetControllers.putIfAbsent(
      accountId,
      () => StreamController<List<PlannerTarget>>.broadcast(),
    );
  }

  StreamController<List<IncomeSource>> _getIncomeController(String accountId) {
    return _incomeControllers.putIfAbsent(
      accountId,
      () => StreamController<List<IncomeSource>>.broadcast(),
    );
  }

  void _notifyTargets(String accountId) {
    final list = _targets.where((t) => t.accountId == accountId).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    _getTargetController(accountId).add(list);
  }

  void _notifyIncome(String accountId) {
    _getIncomeController(accountId).add(List.unmodifiable(_incomeSources));
  }

  @override
  Stream<List<PlannerTarget>> watchTargets(String accountId) async* {
    yield await getTargets(accountId);
    yield* _getTargetController(accountId).stream;
  }

  @override
  Stream<List<IncomeSource>> watchIncomeSources(String accountId) async* {
    yield await getIncomeSources(accountId);
    yield* _getIncomeController(accountId).stream;
  }

  List<PlannerTarget> getTargetsSync(String accountId) {
    final list = _targets.where((t) => t.accountId == accountId).toList();
    list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return list;
  }

  List<IncomeSource> getIncomeSourcesSync(String accountId) {
    return List.unmodifiable(_incomeSources);
  }

  ResourceState getResourceStateSync(String accountId) {
    return _resources;
  }

  @override
  Future<List<PlannerTarget>> getTargets(String accountId) async {
    return getTargetsSync(accountId);
  }

  @override
  Future<void> saveTarget(PlannerTarget target) async {
    final idx = _targets.indexWhere((t) => t.id == target.id);
    if (idx != -1) {
      _targets[idx] = target;
    } else {
      _targets.add(target);
    }
    _notifyTargets(target.accountId);
  }

  @override
  Future<void> deleteTarget(String targetId) async {
    final idx = _targets.indexWhere((t) => t.id == targetId);
    if (idx != -1) {
      final accountId = _targets[idx].accountId;
      _targets.removeAt(idx);
      _notifyTargets(accountId);
    }
  }

  @override
  Future<void> reorderTargets(String accountId, List<String> targetIds) async {
    for (int i = 0; i < targetIds.length; i++) {
      final id = targetIds[i];
      final idx = _targets.indexWhere((t) => t.id == id);
      if (idx != -1) {
        _targets[idx] = _targets[idx].copyWith(orderIndex: i);
      }
    }
    _notifyTargets(accountId);
  }

  @override
  Future<ResourceState> getResourceState(String accountId) async {
    return _resources;
  }

  @override
  Future<void> saveResourceState(
    String accountId,
    ResourceState resources,
  ) async {
    _resources = resources;
  }

  @override
  Future<List<IncomeSource>> getIncomeSources(String accountId) async {
    return List.unmodifiable(_incomeSources);
  }

  @override
  Future<void> saveIncomeSource(String accountId, IncomeSource source) async {
    final idx = _incomeSources.indexWhere((s) => s.id == source.id);
    if (idx != -1) {
      _incomeSources[idx] = source;
    } else {
      _incomeSources.add(source);
    }
    _notifyIncome(accountId);
  }

  @override
  Future<void> deleteIncomeSource(String sourceId) async {
    _incomeSources.removeWhere((s) => s.id == sourceId);
    for (final accId in _incomeControllers.keys) {
      _notifyIncome(accId);
    }
  }
}
