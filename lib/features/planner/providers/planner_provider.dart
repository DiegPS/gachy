import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock_provider.dart';
import '../../../data/reference/banner_catalog.dart';
import '../../../data/reference/reference_data_service.dart';
import '../../../domain/services/planner_configuration.dart';

import '../../../domain/models/planner_target.dart';
import '../../../domain/models/resource_state.dart';
import '../../../domain/models/income_source.dart';
import '../../../domain/repositories/planner_repository.dart';
import '../../../domain/services/planner_engine.dart';
import '../../../data/repositories/drift/drift_planner_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../accounts/providers/account_provider.dart';
import '../../resources/providers/resource_provider.dart';
import '../../wishes/providers/pity_provider.dart';
import '../../wishes/providers/weapon_fate_provider.dart';
import '../../wishes/providers/current_banner_provider.dart';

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

final plannerBannerCatalogProvider = FutureProvider<List<BannerEntry>>((
  ref,
) async {
  await ref
      .watch(referenceDataServiceProvider)
      .initialize(backgroundRefresh: false);
  return BannerCatalog.registeredBanners;
});

final plannerNowProvider = Provider<DateTime>((ref) {
  ref.watch(currentTimeProvider);
  final now = ref.watch(clockProvider)().toUtc();
  final targets =
      ref.watch(plannerTargetsProvider).value ?? const <PlannerTarget>[];
  final next =
      targets.map((t) => t.deadline).where((d) => !d.isBefore(now)).toList()
        ..sort();
  if (next.isNotEmpty) {
    final timer = Timer(
      next.first.difference(now) + const Duration(milliseconds: 1),
      ref.invalidateSelf,
    );
    ref.onDispose(timer.cancel);
  }
  return ref.watch(clockProvider)().toUtc();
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
  final account = ref.watch(activeAccountProvider);
  final fateAsync = ref.watch(activeWeaponFateProvider);
  final fate = fateAsync.isLoading ? null : fateAsync.value;
  final banner = ref.watch(currentWeaponBannerProvider).value;
  final now = ref.watch(plannerNowProvider);
  return engine.evaluatePlan(
    targets: targets,
    currentResources: resources,
    characterPity: charPity,
    weaponPity: weaponPity,
    incomeSources: income,
    now: now,
    weaponFateState:
        fate?.accountId == account?.internalId &&
            fate?.bannerId == banner?.id &&
            banner != null &&
            banner.isIntervalActiveAt(
              wishTimeUtc: now,
              server: account?.server,
              uid: account?.uid,
            )
        ? fate
        : null,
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
    target = await _prepareTarget(target);
    final existing = await _repository.getTargets(target.accountId);
    final nextOrder =
        existing.fold<int>(
          -1,
          (max, t) => t.orderIndex > max ? t.orderIndex : max,
        ) +
        1;
    await _repository.saveTarget(target.copyWith(orderIndex: nextOrder));
  }

  Future<void> updateTarget(PlannerTarget target) async {
    target = await _prepareTarget(target);
    await _repository.saveTarget(target);
  }

  Future<PlannerTarget> _prepareTarget(PlannerTarget target) async {
    if (_accountId.isEmpty || target.accountId != _accountId) {
      throw StateError('Account changed.');
    }
    if (target.dateSource == TargetDateSource.officialBanner) {
      final account = ref.read(activeAccountProvider)!;
      final catalog = await ref.read(plannerBannerCatalogProvider.future);
      final banner = catalog
          .where((b) => b.id == target.bannerInstanceId)
          .firstOrNull;
      if (banner == null ||
          !{
            banner.featuredItemId,
            banner.secondaryFeaturedItemId,
          }.contains(target.canonicalItemId) ||
          (banner.gachaType == '302') != (target.itemType.name == 'weapon')) {
        throw ArgumentError(PlannerValidationIssue.identity.name);
      }
      target = target.copyWith(
        availableFrom: banner.getStartUtc(
          server: account.server,
          uid: account.uid,
        ),
        deadline: banner.getEndUtc(server: account.server, uid: account.uid),
      );
    }
    if (!ref.mounted || ref.read(activeAccountIdProvider) != target.accountId) {
      throw StateError('Account changed.');
    }
    final issue = const PlannerConfiguration().validateTarget(
      target,
      ref.read(clockProvider)(),
    );
    if (issue != null) throw ArgumentError(issue.name);
    return target;
  }

  Future<void> saveIncomeSource(String accountId, IncomeSource source) async {
    if (accountId.isEmpty || accountId != _accountId) {
      throw StateError('Account changed.');
    }
    final issue = const PlannerConfiguration().validateIncome(source);
    if (issue != null) throw ArgumentError(issue.name);
    await _repository.saveIncomeSource(
      accountId,
      source.frequency == IncomeFrequency.oneTime
          ? source.copyWith(endDate: source.startDate)
          : source,
    );
  }

  Future<void> deleteIncomeSource(String id) async {
    if (!state.incomeSources.any((s) => s.id == id)) {
      throw StateError('Income source not found.');
    }
    await _repository.deleteIncomeSource(id);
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
    await _repository.reorderTargets(
      _accountId,
      targets.map((t) => t.id).toList(),
    );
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
