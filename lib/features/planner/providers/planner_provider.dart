import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/planner_target.dart';
import '../../../domain/models/resource_state.dart';
import '../../../domain/models/income_source.dart';
import '../../../domain/repositories/planner_repository.dart';
import '../../../domain/services/planner_engine.dart';
import '../../../data/repositories/drift/drift_planner_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../accounts/providers/account_provider.dart';
import '../../resources/providers/resource_provider.dart';
import '../../overview/providers/overview_provider.dart';

final plannerRepositoryProvider = Provider<PlannerRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return repositoryOrOverride(
    database: db,
    override: ref.watch(repositoryOverridesProvider)?.planner,
    persistent: DriftPlannerRepository.new,
  );
});

final plannerEngineProvider = Provider<PlannerEngine>((ref) {
  return const PlannerEngine();
});

/// Streams planner targets for active account
final plannerTargetsProvider = StreamProvider<List<PlannerTarget>>((ref) {
  final accountId = ref.watch(activeAccountIdProvider);
  final repo = ref.watch(plannerRepositoryProvider);
  return repo.watchTargets(accountId);
});

/// Streams income sources for active account
final incomeSourcesProvider = StreamProvider<List<IncomeSource>>((ref) {
  final accountId = ref.watch(activeAccountIdProvider);
  final repo = ref.watch(plannerRepositoryProvider);
  return repo.watchIncomeSources(accountId);
});

final plannerSimulationProvider = Provider<PlannerSimulationResult?>((ref) {
  final targetsAsync = ref.watch(plannerTargetsProvider);
  final targets = targetsAsync.value ?? const [];

  final resourcesAsync = ref.watch(resourcesProvider);
  final resources = resourcesAsync.value ?? const ResourceState();

  final charPity = ref.watch(characterPityProvider);
  final weaponPity = ref.watch(weaponPityProvider);

  final incomeAsync = ref.watch(incomeSourcesProvider);
  final income = incomeAsync.value ?? const [];

  final engine = ref.watch(plannerEngineProvider);
  return engine.evaluatePlan(
    targets: targets,
    currentResources: resources,
    characterPity: charPity,
    weaponPity: weaponPity,
    incomeSources: income,
  );
});

/// Projection for the very next goal target
final nextTargetPlanProvider = Provider<TargetPlanResult?>((ref) {
  final sim = ref.watch(plannerSimulationProvider);
  if (sim != null && sim.targetResults.isNotEmpty) {
    return sim.targetResults.first;
  }
  return null;
});

class PlannerState {
  final List<PlannerTarget> targets;
  final ResourceState resources;
  final List<IncomeSource> incomeSources;
  final PlannerSimulationResult? simulation;
  final bool isLoading;

  const PlannerState({
    required this.targets,
    required this.resources,
    required this.incomeSources,
    this.simulation,
    this.isLoading = false,
  });

  PlannerState copyWith({
    List<PlannerTarget>? targets,
    ResourceState? resources,
    List<IncomeSource>? incomeSources,
    PlannerSimulationResult? simulation,
    bool? isLoading,
  }) {
    return PlannerState(
      targets: targets ?? this.targets,
      resources: resources ?? this.resources,
      incomeSources: incomeSources ?? this.incomeSources,
      simulation: simulation ?? this.simulation,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PlannerNotifier extends Notifier<PlannerState> {
  late PlannerRepository _repository;
  late String _accountId;

  @override
  PlannerState build() {
    _repository = ref.watch(plannerRepositoryProvider);
    final activeAccount = ref.watch(activeAccountProvider);
    _accountId = activeAccount?.internalId ?? '';

    final targetsAsync = ref.watch(plannerTargetsProvider);
    final resourcesAsync = ref.watch(resourcesProvider);
    final incomeAsync = ref.watch(incomeSourcesProvider);
    final simulation = ref.watch(plannerSimulationProvider);

    final targets = targetsAsync.value ?? const [];
    final resources = resourcesAsync.value ?? const ResourceState();
    final income = incomeAsync.value ?? const [];

    final isLoading = targetsAsync.isLoading && targets.isEmpty;

    return PlannerState(
      targets: targets,
      resources: resources,
      incomeSources: income,
      simulation: simulation,
      isLoading: isLoading,
    );
  }

  Future<void> addTarget(PlannerTarget target) async {
    await _repository.saveTarget(target);
  }

  Future<void> updateTarget(PlannerTarget target) async {
    await _repository.saveTarget(target);
  }

  Future<void> deleteTarget(String targetId) async {
    await _repository.deleteTarget(targetId);
  }

  Future<void> reorderTarget(int oldIndex, int newIndex) async {
    final currentTargets = state.targets;
    if (oldIndex < 0 ||
        oldIndex >= currentTargets.length ||
        newIndex < 0 ||
        newIndex >= currentTargets.length) {
      return;
    }
    final targets = List<PlannerTarget>.from(currentTargets);
    final item = targets.removeAt(oldIndex);
    targets.insert(newIndex, item);
    for (int i = 0; i < targets.length; i++) {
      final updated = targets[i].copyWith(orderIndex: i);
      await _repository.saveTarget(updated);
    }
  }

  Future<void> updateResources(ResourceState newResources) async {
    await ref
        .read(resourceRepositoryProvider)
        .saveResources(_accountId, newResources);
  }

  Future<void> toggleIncomeSource(String id, bool enabled) async {
    final idx = state.incomeSources.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final updated = state.incomeSources[idx].copyWith(isEnabled: enabled);
      await _repository.saveIncomeSource(_accountId, updated);
    }
  }
}

final plannerProvider = NotifierProvider<PlannerNotifier, PlannerState>(
  PlannerNotifier.new,
);
