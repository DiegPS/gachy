import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/resource_state.dart';
import '../../../domain/models/resource_summary.dart';
import '../../../domain/repositories/resource_repository.dart';
import '../../../domain/services/resource_calculator.dart';
import '../../../data/repositories/drift/drift_resource_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../accounts/providers/account_provider.dart';

final resourceRepositoryProvider = Provider<ResourceRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return repositoryOrOverride(
    database: db,
    override: ref.watch(repositoryOverridesProvider)?.resources,
    persistent: DriftResourceRepository.new,
  );
});

final resourceCalculatorProvider = Provider<ResourceCalculator>((ref) {
  return const ResourceCalculator();
});

/// Watches the active account ID and streams resources for that account
final resourcesProvider = StreamProvider<ResourceState>((ref) {
  final accountId = ref.watch(activeAccountIdProvider);
  final repo = ref.watch(resourceRepositoryProvider);
  return repo.watchResources(accountId);
});

/// Derived single source of truth for resource calculations
final resourceSummaryProvider = Provider<ResourceSummary>((ref) {
  final resAsync = ref.watch(resourcesProvider);
  final resources = resAsync.value ?? const ResourceState();
  final calc = ref.watch(resourceCalculatorProvider);
  return calc.calculateSummary(resources);
});
