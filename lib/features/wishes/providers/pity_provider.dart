import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/pity_status.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/services/pity_calculator.dart';
import '../../../domain/services/guarantee_calculator.dart';
import '../../../domain/services/radiance_calculator.dart';
import '../../settings/providers/settings_provider.dart';
import 'wish_history_provider.dart';
import 'weapon_fate_provider.dart';
import '../../accounts/providers/account_provider.dart';
import '../../../domain/games/hoyo_game_profile.dart';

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
  final profile = HoyoGameProfile.forGame(
    activeAccount?.gameId ?? HoyoGameProfile.genshin.gameId,
  );
  final primaryType = profile.primaryBannerType;

  final charWishesAsc =
      allWishes.where((w) => w.bannerType == primaryType).toList()
        ..sort(_compareWishesAscending);

  const pityCalc = PityCalculator();
  const guaranteeCalc = GuaranteeCalculator();
  const radianceCalc = RadianceCalculator();

  final charPityRes = pityCalc.calculatePityChain(
    wishesChronologicalAscending: charWishesAsc,
    bannerType: primaryType,
    server: activeAccount?.server,
    uid: activeAccount?.uid,
  );

  final guaranteeState = activeAccount?.gameId == HoyoGameProfile.genshin.gameId
      ? guaranteeCalc.determineGuaranteeState(
          wishesChronologicalAscending: charWishesAsc,
          bannerType: primaryType,
          server: activeAccount?.server,
          uid: activeAccount?.uid,
        )
      : charPityRes.currentGuarantee;

  final charFiveStars = charPityRes.wishesWithCalculatedPity
      .where((w) => w.rarity == 5)
      .toList();
  final radianceRes = activeAccount?.gameId == HoyoGameProfile.genshin.gameId
      ? radianceCalc.evaluateRadiance(
          characterFiveStarsChronological: charFiveStars,
        )
      : const RadianceStateResult(
          state: RadianceState.inactive,
          lossStreak: 0,
          description: 'Not applicable to this game.',
        );
  final showRadiance = ref.watch(
    settingsProvider.select((settings) => settings.showRadiancePredictions),
  );

  return BannerPityInfo(
    bannerType: primaryType,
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
  final activeAccount = ref.watch(activeAccountProvider);
  final isGenshin = activeAccount?.gameId == HoyoGameProfile.genshin.gameId;
  final configuredFatePoints = isGenshin
      ? ref.watch(weaponFatePointsProvider)
      : null;
  final secondaryType = HoyoGameProfile.forGame(
    activeAccount?.gameId ?? HoyoGameProfile.genshin.gameId,
  ).secondaryBannerType;

  final weaponWishesAsc =
      allWishes.where((w) => w.bannerType == secondaryType).toList()
        ..sort(_compareWishesAscending);

  const pityCalc = PityCalculator();
  final weaponPityRes = pityCalc.calculatePityChain(
    wishesChronologicalAscending: weaponWishesAsc,
    bannerType: secondaryType,
  );

  return BannerPityInfo(
    bannerType: secondaryType,
    currentPity: weaponPityRes.currentPity,
    fourStarPity: weaponPityRes.fourStarPity,
    guaranteeState: isGenshin
        ? GuaranteeState.unknown
        : weaponPityRes.currentGuarantee,
    fatePoints: configuredFatePoints,
    isHistoryComplete: weaponPityRes.isHistoryComplete,
  );
});

/// Derived Standard Wish Pity from chronological wish history
final standardPityProvider = Provider<BannerPityInfo>((ref) {
  final allWishes = _resolveWishes(ref);
  final activeAccount = ref.watch(activeAccountProvider);
  final standardType = HoyoGameProfile.forGame(
    activeAccount?.gameId ?? HoyoGameProfile.genshin.gameId,
  ).standardBannerType;

  final standardWishesAsc =
      allWishes.where((w) => w.bannerType == standardType).toList()
        ..sort(_compareWishesAscending);

  const pityCalc = PityCalculator();
  final standardPityRes = pityCalc.calculatePityChain(
    wishesChronologicalAscending: standardWishesAsc,
    bannerType: standardType,
  );

  return BannerPityInfo(
    bannerType: standardType,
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
