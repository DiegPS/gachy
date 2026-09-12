import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock_provider.dart';
import '../../../domain/models/weapon_fate_state.dart';
import '../../../domain/repositories/weapon_fate_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/repositories/drift/drift_weapon_fate_repository.dart';
import '../../accounts/providers/account_provider.dart';
import 'current_banner_provider.dart';

final weaponFateRepositoryProvider = Provider<WeaponFateRepository?>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database == null ? null : DriftWeaponFateRepository(database);
});

final activeWeaponFateProvider =
    AsyncNotifierProvider<WeaponFateNotifier, WeaponFateState?>(
      WeaponFateNotifier.new,
    );
final weaponFatePointsProvider = Provider<int?>(
  (ref) => ref.watch(activeWeaponFateProvider).value?.fatePoints,
);

class WeaponFateNotifier extends AsyncNotifier<WeaponFateState?> {
  @override
  Future<WeaponFateState?> build() async {
    final repository = ref.watch(weaponFateRepositoryProvider);
    final accountId = ref.watch(activeAccountIdProvider);
    final banner = await ref.watch(currentWeaponBannerProvider.future);
    if (repository == null || accountId.isEmpty || banner == null) return null;
    return repository.getState(accountId: accountId, bannerId: banner.id);
  }

  Future<void> save({
    required String accountId,
    required String bannerId,
    required int? points,
    required String? selectedWeaponItemId,
  }) async {
    final repository = ref.read(weaponFateRepositoryProvider);
    final banner = ref.read(currentWeaponBannerProvider).value;
    if (repository == null ||
        ref.read(activeAccountIdProvider) != accountId ||
        banner == null ||
        banner.id != bannerId ||
        !banner.isIntervalActiveAt(
          wishTimeUtc: ref.read(clockProvider)().toUtc(),
          server: ref.read(activeAccountProvider)?.server,
          uid: ref.read(activeAccountProvider)?.uid,
        )) {
      throw StateError('The active account or weapon banner changed.');
    }
    if (points != null &&
        (points < 0 ||
            points > 1 ||
            selectedWeaponItemId == null ||
            !{
              banner.featuredItemId,
              banner.secondaryFeaturedItemId,
            }.contains(selectedWeaponItemId))) {
      throw ArgumentError('Select a featured weapon and valid fate points.');
    }
    final next = points == null
        ? null
        : WeaponFateState(
            accountId: accountId,
            bannerId: bannerId,
            fatePoints: points,
            selectedWeaponItemId: selectedWeaponItemId,
            updatedAt: ref.read(clockProvider)().toUtc(),
          );
    if (next == null) {
      await repository.clearState(accountId: accountId, bannerId: bannerId);
    } else {
      await repository.saveState(next);
    }
    if (ref.mounted) ref.invalidateSelf();
  }
}
