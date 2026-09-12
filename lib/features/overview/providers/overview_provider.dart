import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/pity_status.dart';
import '../../../domain/models/resource_summary.dart';
import '../../../domain/models/resource_state.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/services/planner_engine.dart';
import '../../resources/providers/resource_provider.dart';
import '../../planner/providers/planner_provider.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../../wishes/providers/pity_provider.dart';
import '../../accounts/providers/account_provider.dart';
export '../../wishes/providers/pity_provider.dart';
export '../../wishes/providers/weapon_fate_provider.dart';
export '../../wishes/providers/current_banner_provider.dart';
export '../../../domain/models/resource_summary.dart';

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
  final isGenshin =
      ref.watch(activeAccountProvider)?.gameId == GameId.genshinImpact;
  final resources = isGenshin
      ? ref.watch(resourceSummaryProvider)
      : ResourceSummary.fromResources(const ResourceState());
  final nextTargetPlan = isGenshin ? ref.watch(nextTargetPlanProvider) : null;
  final recentFiveStars = ref.watch(recentFiveStarsProvider);
  final allWishesAsync = ref.watch(allWishesForAccountProvider);
  final allWishes = allWishesAsync.value ?? const <Wish>[];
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
