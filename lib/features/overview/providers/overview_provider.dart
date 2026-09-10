import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/pity_status.dart';
import '../../../domain/models/resource_summary.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/models/banner_type.dart';
import '../../../domain/models/weapon_fate_state.dart';
import '../../../domain/repositories/weapon_fate_repository.dart';
import '../../../domain/services/pity_calculator.dart';
import '../../../domain/services/guarantee_calculator.dart';
import '../../../domain/services/radiance_calculator.dart';
import '../../../domain/services/planner_engine.dart';
import '../../../data/reference/banner_catalog.dart';
import '../../../data/reference/reference_data_service.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/repositories/drift/drift_weapon_fate_repository.dart';
import '../../accounts/providers/account_provider.dart';
import '../../resources/providers/resource_provider.dart';
import '../../planner/providers/planner_provider.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../../settings/providers/settings_provider.dart';

export '../../../domain/models/resource_summary.dart';

List<Wish> _resolveWishes(Ref ref) {
  final wishesAsync = ref.watch(allWishesForAccountProvider);
  return wishesAsync.value ?? const [];
}

/// Character event banners active for the selected account's server.
///
/// Slots 301 and 400 share pity but can promote different characters at the
/// same time, so Overview keeps both instead of treating 301 as the only
/// display banner.
final currentCharacterBannersProvider = FutureProvider<List<BannerEntry>>((
  ref,
) async {
  final activeAccount = ref.watch(activeAccountProvider);
  if (activeAccount == null) return const [];

  final referenceData = ref.watch(referenceDataServiceProvider);
  final now = DateTime.now().toUtc();
  final localBanners = BannerCatalog.findActiveCharacterBannersAt(
    wishTimeUtc: now,
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
  if (localBanners.isNotEmpty) {
    referenceData.initialize(backgroundRefresh: true);
    return localBanners;
  }

  await referenceData.initialize(backgroundRefresh: false);
  return BannerCatalog.findActiveCharacterBannersAt(
    wishTimeUtc: now,
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
});

/// Weapon Event banner active for the selected account's server.
final currentWeaponBannerProvider = FutureProvider<BannerEntry?>((ref) async {
  final activeAccount = ref.watch(activeAccountProvider);
  if (activeAccount == null) return null;

  final referenceData = ref.watch(referenceDataServiceProvider);
  final now = DateTime.now().toUtc();
  final localBanner = BannerCatalog.findActiveBanner(
    wishTimeUtc: now,
    gachaType: '302',
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
  if (localBanner != null) {
    referenceData.initialize(backgroundRefresh: true);
    return localBanner;
  }

  await referenceData.initialize(backgroundRefresh: false);
  return BannerCatalog.findActiveBanner(
    wishTimeUtc: now,
    gachaType: '302',
    server: activeAccount.server,
    uid: activeAccount.uid,
  );
});

int _compareWishesAscending(Wish a, Wish b) {
  final timeCmp = a.time.compareTo(b.time);
  if (timeCmp != 0) return timeCmp;
  final idA = a.externalWishId ?? a.id;
  final idB = b.externalWishId ?? b.id;
  return idA.compareTo(idB);
}

/// Derived Character Event Pity from chronological wish history
final characterPityProvider = Provider<BannerPityInfo>((ref) {
  final allWishes = _resolveWishes(ref);
  final activeAccount = ref.watch(activeAccountProvider);

  final charWishesAsc =
      allWishes
          .where(
            (w) =>
                w.bannerType == BannerType.characterEvent ||
                w.gachaType == '301' ||
                w.gachaType == '400',
          )
          .toList()
        ..sort(_compareWishesAscending);

  const pityCalc = PityCalculator();
  const guaranteeCalc = GuaranteeCalculator();
  const radianceCalc = RadianceCalculator();

  final charPityRes = pityCalc.calculatePityChain(
    wishesChronologicalAscending: charWishesAsc,
    bannerType: BannerType.characterEvent,
    server: activeAccount?.server,
    uid: activeAccount?.uid,
  );

  final guaranteeState = guaranteeCalc.determineGuaranteeState(
    wishesChronologicalAscending: charWishesAsc,
    bannerType: BannerType.characterEvent,
    server: activeAccount?.server,
    uid: activeAccount?.uid,
  );

  final charFiveStars = charPityRes.wishesWithCalculatedPity
      .where((w) => w.rarity == 5)
      .toList();
  final radianceRes = radianceCalc.evaluateRadiance(
    characterFiveStarsChronological: charFiveStars,
  );
  final showRadiance = ref.watch(
    settingsProvider.select((settings) => settings.showRadiancePredictions),
  );

  return BannerPityInfo(
    bannerType: BannerType.characterEvent,
    currentPity: charPityRes.currentPity,
    fourStarPity: charPityRes.fourStarPity,
    guaranteeState: guaranteeState,
    radianceState: showRadiance ? radianceRes.state : RadianceState.inactive,
    radianceCount: showRadiance ? radianceRes.counter : 0,
    radianceMax: radianceRes.max,
    isHistoryComplete: charPityRes.isHistoryComplete,
  );
});

final weaponFatePointsProvider =
    NotifierProvider<WeaponFatePointsNotifier, int?>(
      WeaponFatePointsNotifier.new,
    );

class WeaponFatePointsNotifier extends Notifier<int?> {
  WeaponFateRepository? _repository;
  String? _accountId;
  String? _bannerId;

  @override
  int? build() {
    final database = ref.watch(appDatabaseProvider);
    final account = ref.watch(activeAccountProvider);
    final banner = ref.watch(currentWeaponBannerProvider).value;
    _repository = database == null ? null : DriftWeaponFateRepository(database);
    _accountId = account?.internalId;
    _bannerId = banner?.id;
    final accountId = _accountId;
    final bannerId = _bannerId;
    final repository = _repository;
    if (repository != null && accountId != null && bannerId != null) {
      Future.microtask(() async {
        final saved = await repository.getState(
          accountId: accountId,
          bannerId: bannerId,
        );
        if (ref.mounted && _accountId == accountId && _bannerId == bannerId) {
          state = saved?.fatePoints;
        }
      });
    }
    return null;
  }

  Future<void> setFatePoints(int? points) async {
    final repository = _repository;
    final accountId = _accountId;
    final bannerId = _bannerId;
    if (repository == null || accountId == null || bannerId == null) {
      throw StateError('No active account and weapon banner are available.');
    }
    if (points == null) {
      await repository.clearState(accountId: accountId, bannerId: bannerId);
    } else {
      await repository.saveState(
        WeaponFateState(
          accountId: accountId,
          bannerId: bannerId,
          fatePoints: points.clamp(0, 1),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    }
    if (!ref.mounted) return;
    state = points;
  }
}

/// Derived Weapon Event Pity from chronological wish history
final weaponPityProvider = Provider<BannerPityInfo>((ref) {
  final allWishes = _resolveWishes(ref);
  final configuredFatePoints = ref.watch(weaponFatePointsProvider);

  final weaponWishesAsc =
      allWishes.where((w) => w.bannerType == BannerType.weaponEvent).toList()
        ..sort(_compareWishesAscending);

  const pityCalc = PityCalculator();
  final weaponPityRes = pityCalc.calculatePityChain(
    wishesChronologicalAscending: weaponWishesAsc,
    bannerType: BannerType.weaponEvent,
  );

  return BannerPityInfo(
    bannerType: BannerType.weaponEvent,
    currentPity: weaponPityRes.currentPity,
    fourStarPity: weaponPityRes.fourStarPity,
    guaranteeState: GuaranteeState.unknown,
    fatePoints: configuredFatePoints,
    isHistoryComplete: weaponPityRes.isHistoryComplete,
  );
});

/// Derived Standard Wish Pity from chronological wish history
final standardPityProvider = Provider<BannerPityInfo>((ref) {
  final allWishes = _resolveWishes(ref);

  final standardWishesAsc =
      allWishes.where((w) => w.bannerType == BannerType.standard).toList()
        ..sort(_compareWishesAscending);

  const pityCalc = PityCalculator();
  final standardPityRes = pityCalc.calculatePityChain(
    wishesChronologicalAscending: standardWishesAsc,
    bannerType: BannerType.standard,
  );

  return BannerPityInfo(
    bannerType: BannerType.standard,
    currentPity: standardPityRes.currentPity,
    fourStarPity: standardPityRes.fourStarPity,
    guaranteeState: GuaranteeState.unknown,
    isHistoryComplete: standardPityRes.isHistoryComplete,
  );
});

/// Chronologically recent 5★ pulls (up to 4) derived from wish history
final recentFiveStarsProvider = Provider<List<Wish>>((ref) {
  final allWishes = _resolveWishes(ref);
  final fiveStars = allWishes.where((w) => w.rarity == 5).toList();
  fiveStars.sort((a, b) => _compareWishesAscending(b, a));
  return fiveStars.take(4).toList();
});

class OverviewState {
  final BannerPityInfo characterPity;
  final BannerPityInfo weaponPity;
  final BannerPityInfo standardPity;
  final ResourceSummary resources;
  final TargetPlanResult? nextTargetPlan;
  final List<Wish> recentFiveStars;
  final int totalWishes;
  final bool isLoading;

  const OverviewState({
    required this.characterPity,
    required this.weaponPity,
    required this.standardPity,
    required this.resources,
    this.nextTargetPlan,
    required this.recentFiveStars,
    required this.totalWishes,
    this.isLoading = false,
  });

  OverviewState copyWith({
    BannerPityInfo? characterPity,
    BannerPityInfo? weaponPity,
    BannerPityInfo? standardPity,
    ResourceSummary? resources,
    TargetPlanResult? nextTargetPlan,
    List<Wish>? recentFiveStars,
    int? totalWishes,
    bool? isLoading,
  }) {
    return OverviewState(
      characterPity: characterPity ?? this.characterPity,
      weaponPity: weaponPity ?? this.weaponPity,
      standardPity: standardPity ?? this.standardPity,
      resources: resources ?? this.resources,
      nextTargetPlan: nextTargetPlan ?? this.nextTargetPlan,
      recentFiveStars: recentFiveStars ?? this.recentFiveStars,
      totalWishes: totalWishes ?? this.totalWishes,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Pure data-driven OverviewState derived entirely from Domain Engines and active repositories.
final overviewProvider = Provider<OverviewState>((ref) {
  final charPity = ref.watch(characterPityProvider);
  final weaponPity = ref.watch(weaponPityProvider);
  final standardPity = ref.watch(standardPityProvider);
  final resources = ref.watch(resourceSummaryProvider);
  final nextTargetPlan = ref.watch(nextTargetPlanProvider);
  final recentFiveStars = ref.watch(recentFiveStarsProvider);
  final allWishesAsync = ref.watch(allWishesForAccountProvider);
  final allWishes = _resolveWishes(ref);
  final totalWishes = allWishes.length;

  return OverviewState(
    characterPity: charPity,
    weaponPity: weaponPity,
    standardPity: standardPity,
    resources: resources,
    nextTargetPlan: nextTargetPlan,
    recentFiveStars: recentFiveStars,
    totalWishes: totalWishes,
    isLoading: allWishesAsync.isLoading,
  );
});
