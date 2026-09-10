import 'package:flutter/material.dart';

import 'wish.dart';

enum PlayerTitleTone { neutral, gold, danger, success, warning, goldLight }

enum PlayerTitleKind {
  noviceExplorer,
  celestiaChosen,
  honoraryBennett,
  earlyPityMaster,
  hardPityVip,
  destinyTraveler,
}

class PlayerTitleInfo {
  final PlayerTitleKind kind;
  final IconData icon;
  final PlayerTitleTone tone;

  const PlayerTitleInfo({
    required this.kind,
    required this.icon,
    required this.tone,
  });

  factory PlayerTitleInfo.unranked() => const PlayerTitleInfo(
    kind: PlayerTitleKind.noviceExplorer,
    icon: Icons.explore_outlined,
    tone: PlayerTitleTone.neutral,
  );
}

class NemesisInfo {
  final String itemName;
  final int count;
  final double percentageOfLosses;

  const NemesisInfo({
    required this.itemName,
    required this.count,
    required this.percentageOfLosses,
  });
}

class MostRepeatedItem {
  final String itemName;
  final int count;
  final int copiesAboveC6; // For 4-star characters: count - 7 if > 7
  final WishItemType type;

  const MostRepeatedItem({
    required this.itemName,
    required this.count,
    required this.copiesAboveC6,
    required this.type,
  });
}

class ExtremePullInfo {
  final String itemName;
  final int pity;
  final DateTime time;
  final String bannerName;
  final int costPrimogems;

  const ExtremePullInfo({
    required this.itemName,
    required this.pity,
    required this.time,
    required this.bannerName,
    required this.costPrimogems,
  });
}

enum MysticHourSlot { none, overnight, morning, afternoon, evening }

class ExtremesOfFate {
  final ExtremePullInfo? luckiest;
  final ExtremePullInfo? hardest;

  const ExtremesOfFate({this.luckiest, this.hardest});
}

class FiftyFiftyStreaks {
  final int longestWinStreak;
  final int longestLossStreak;
  final int currentStreak; // Positive for wins, negative for losses
  final int earlyPullsCount;
  final double earlyPullsPercentage;

  const FiftyFiftyStreaks({
    required this.longestWinStreak,
    required this.longestLossStreak,
    required this.currentStreak,
    required this.earlyPullsCount,
    required this.earlyPullsPercentage,
  });

  factory FiftyFiftyStreaks.empty() => const FiftyFiftyStreaks(
    longestWinStreak: 0,
    longestLossStreak: 0,
    currentStreak: 0,
    earlyPullsCount: 0,
    earlyPullsPercentage: 0.0,
  );
}

class MysticHabitsInfo {
  final MysticHourSlot peakHourSlot;
  final int peakHourCount;
  final double peakHourPercentage;
  final int luckiestWeekday;
  final int luckiestDayCount;
  final DateTime? floodDay;
  final int floodDayCount;

  const MysticHabitsInfo({
    required this.peakHourSlot,
    required this.peakHourCount,
    required this.peakHourPercentage,
    required this.luckiestWeekday,
    required this.luckiestDayCount,
    this.floodDay,
    required this.floodDayCount,
  });

  factory MysticHabitsInfo.empty() => const MysticHabitsInfo(
    peakHourSlot: MysticHourSlot.none,
    peakHourCount: 0,
    peakHourPercentage: 0.0,
    luckiestWeekday: 0,
    luckiestDayCount: 0,
    floodDay: null,
    floodDayCount: 0,
  );
}

class PrimogemEconomyInfo {
  final int totalPrimogems;
  final int welkinMoonEquivalent;
  final int avgPromotionalCostPrimogems;
  final double avgPromotionalPulls;
  final int totalPromotionalFiveStars;

  const PrimogemEconomyInfo({
    required this.totalPrimogems,
    required this.welkinMoonEquivalent,
    required this.avgPromotionalCostPrimogems,
    required this.avgPromotionalPulls,
    required this.totalPromotionalFiveStars,
  });

  factory PrimogemEconomyInfo.empty() => const PrimogemEconomyInfo(
    totalPrimogems: 0,
    welkinMoonEquivalent: 0,
    avgPromotionalCostPrimogems: 0,
    avgPromotionalPulls: 0.0,
    totalPromotionalFiveStars: 0,
  );
}

class CuriousInsightsData {
  final PlayerTitleInfo playerTitle;
  final NemesisInfo? nemesis;
  final MostRepeatedItem? mostRepeatedFourStar;
  final MostRepeatedItem? kingOfThreeStarWeapons;
  final MostRepeatedItem? favoriteFourStarWeapon;
  final ExtremesOfFate extremes;
  final FiftyFiftyStreaks streaks;
  final MysticHabitsInfo mysticHabits;
  final PrimogemEconomyInfo economy;
  final bool hasEnoughData;

  const CuriousInsightsData({
    required this.playerTitle,
    this.nemesis,
    this.mostRepeatedFourStar,
    this.kingOfThreeStarWeapons,
    this.favoriteFourStarWeapon,
    required this.extremes,
    required this.streaks,
    required this.mysticHabits,
    required this.economy,
    required this.hasEnoughData,
  });

  factory CuriousInsightsData.empty() => CuriousInsightsData(
    playerTitle: PlayerTitleInfo.unranked(),
    extremes: const ExtremesOfFate(),
    streaks: FiftyFiftyStreaks.empty(),
    mysticHabits: MysticHabitsInfo.empty(),
    economy: PrimogemEconomyInfo.empty(),
    hasEnoughData: false,
  );
}
