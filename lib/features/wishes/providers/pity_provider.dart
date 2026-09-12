import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/pity_status.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/models/banner_type.dart';
import '../../../domain/services/pity_calculator.dart';
import '../../../domain/services/guarantee_calculator.dart';
import '../../../domain/services/radiance_calculator.dart';
import '../../settings/providers/settings_provider.dart';
import 'wish_history_provider.dart';
import 'weapon_fate_provider.dart';
import '../../accounts/providers/account_provider.dart';

List<Wish> _resolveWishes(Ref ref) {
  final wishesAsync = ref.watch(allWishesForAccountProvider);
  return wishesAsync.value ?? const [];
}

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
