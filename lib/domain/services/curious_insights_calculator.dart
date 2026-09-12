import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/wish.dart';
import '../models/banner_type.dart';
import '../models/curious_insights.dart';

class CuriousInsightsCalculator {
  const CuriousInsightsCalculator();

  CuriousInsightsData compute(
    List<Wish> wishes, {
    int serverUtcOffsetHours = 0,
  }) {
    if (wishes.isEmpty) {
      return CuriousInsightsData.empty();
    }

    // Sort chronologically ascending for streak tracking
    final sortedWishes = wishes.toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    final fiveStars = sortedWishes.where((w) => w.rarity == 5).toList();
    final fourStars = sortedWishes.where((w) => w.rarity == 4).toList();
    final threeStars = sortedWishes.where((w) => w.rarity == 3).toList();

    // 1. Nemesis (5★ off-banner characters from lost 50/50 on Character Event banners)
    NemesisInfo? nemesis;
    final offBannerFiveStars = fiveStars
        .where(
          (w) =>
              (w.bannerType == BannerType.characterEvent ||
                  w.gachaType == '301' ||
                  w.gachaType == '400') &&
              w.itemType == WishItemType.character &&
              (w.acquisitionContext == AcquisitionContext.offBannerLoss ||
                  (w.acquisitionContext == AcquisitionContext.unknown &&
                      w.result == WishResult.offBanner)),
        )
        .toList();

    if (offBannerFiveStars.isNotEmpty) {
      final lossCounts = <String, int>{};
      for (final w in offBannerFiveStars) {
        lossCounts[w.itemName] = (lossCounts[w.itemName] ?? 0) + 1;
      }
      var maxLossCount = 0;
      var nemesisName = '';
      lossCounts.forEach((name, count) {
        if (count > maxLossCount) {
          maxLossCount = count;
          nemesisName = name;
        }
      });

      final pct = double.parse(
        ((maxLossCount / offBannerFiveStars.length) * 100.0).toStringAsFixed(1),
      );
      nemesis = NemesisInfo(
        itemName: nemesisName,
        count: maxLossCount,
        percentageOfLosses: pct,
      );
    }

    // 2. Most repeated 4★ character
    MostRepeatedItem? mostRepeatedFourStar;
    final fourStarChars = fourStars
        .where((w) => w.itemType == WishItemType.character)
        .toList();

    if (fourStarChars.isNotEmpty) {
      final charCounts = <String, int>{};
      for (final w in fourStarChars) {
        charCounts[w.itemName] = (charCounts[w.itemName] ?? 0) + 1;
      }
      var maxCount = 0;
      var topChar = '';
      charCounts.forEach((name, count) {
        if (count > maxCount) {
          maxCount = count;
          topChar = name;
        }
      });
      mostRepeatedFourStar = MostRepeatedItem(
        itemName: topChar,
        count: maxCount,
        copiesAboveC6: maxCount > 7 ? maxCount - 7 : 0,
        type: WishItemType.character,
      );
    }

    // 3. King of 3★ Weapons
    MostRepeatedItem? kingOfThreeStarWeapons;
    if (threeStars.isNotEmpty) {
      final threeStarCounts = <String, int>{};
      for (final w in threeStars) {
        threeStarCounts[w.itemName] = (threeStarCounts[w.itemName] ?? 0) + 1;
      }
      var maxCount = 0;
      var topWeapon = '';
      threeStarCounts.forEach((name, count) {
        if (count > maxCount) {
          maxCount = count;
          topWeapon = name;
        }
      });
      kingOfThreeStarWeapons = MostRepeatedItem(
        itemName: topWeapon,
        count: maxCount,
        copiesAboveC6: 0,
        type: WishItemType.weapon,
      );
    }

    // 4. Favorite 4★ weapon
    MostRepeatedItem? favoriteFourStarWeapon;
    final fourStarWeapons = fourStars
        .where((w) => w.itemType == WishItemType.weapon)
        .toList();

    if (fourStarWeapons.isNotEmpty) {
      final weaponCounts = <String, int>{};
      for (final w in fourStarWeapons) {
        weaponCounts[w.itemName] = (weaponCounts[w.itemName] ?? 0) + 1;
      }
      var maxCount = 0;
      var topWeapon = '';
      weaponCounts.forEach((name, count) {
        if (count > maxCount) {
          maxCount = count;
          topWeapon = name;
        }
      });
      favoriteFourStarWeapon = MostRepeatedItem(
        itemName: topWeapon,
        count: maxCount,
        copiesAboveC6: 0,
        type: WishItemType.weapon,
      );
    }

    // 5. Extremes of fate (luckiest vs hardest 5★)
    // Requires at least 2 distinct 5★ pulls with pity > 0 to establish a meaningful comparison
    ExtremesOfFate extremes = const ExtremesOfFate();
    final validPityFiveStars = fiveStars.where((w) => w.pity > 0).toList();
    if (validPityFiveStars.length >= 2) {
      final luckiestWish = validPityFiveStars.reduce(
        (a, b) => a.pity < b.pity ? a : b,
      );
      final hardestWish = validPityFiveStars.reduce(
        (a, b) => a.pity > b.pity ? a : b,
      );

      extremes = ExtremesOfFate(
        luckiest: ExtremePullInfo(
          itemName: luckiestWish.itemName,
          pity: luckiestWish.pity,
          time: luckiestWish.time,
          bannerName:
              luckiestWish.bannerName ?? luckiestWish.bannerType.displayName,
          costPrimogems: luckiestWish.pity * 160,
        ),
        hardest: ExtremePullInfo(
          itemName: hardestWish.itemName,
          pity: hardestWish.pity,
          time: hardestWish.time,
          bannerName:
              hardestWish.bannerName ?? hardestWish.bannerType.displayName,
          costPrimogems: hardestWish.pity * 160,
        ),
      );
    }

    // 6. 50/50 Streaks & Early pull rate
    int maxWinStreak = 0;
    int maxLossStreak = 0;
    int currentWins = 0;
    int currentLosses = 0;
    int earlyPullsCount = 0;

    for (final w in fiveStars) {
      // Early pull threshold: weapon soft pity starts at 63; character & standard at 74
      final isWeaponBanner =
          w.bannerType == BannerType.weaponEvent || w.gachaType == '302';
      final isEarly = isWeaponBanner
          ? (w.pity > 0 && w.pity < 63)
          : (w.pity > 0 && w.pity < 74);
      if (isEarly) {
        earlyPullsCount++;
      }

      // Check 50/50 streaks on character banner
      final isCharBanner =
          w.bannerType == BannerType.characterEvent ||
          w.gachaType == '301' ||
          w.gachaType == '400';

      if (isCharBanner) {
        final is5050Win =
            w.acquisitionContext == AcquisitionContext.nonGuaranteedFeatured ||
            (w.acquisitionContext == AcquisitionContext.unknown &&
                w.result == WishResult.featured);
        final is5050Loss =
            w.acquisitionContext == AcquisitionContext.offBannerLoss ||
            (w.acquisitionContext == AcquisitionContext.unknown &&
                w.result == WishResult.offBanner);

        if (is5050Win) {
          currentWins++;
          currentLosses = 0;
          if (currentWins > maxWinStreak) maxWinStreak = currentWins;
        } else if (is5050Loss) {
          currentLosses++;
          currentWins = 0;
          if (currentLosses > maxLossStreak) maxLossStreak = currentLosses;
        }
        // Note: Guaranteed pulls (AcquisitionContext.guaranteed) do not reset loss streaks
        // because the guarantee is the necessary bridge to the next 50/50.
      }
    }

    final earlyPct = validPityFiveStars.isNotEmpty
        ? double.parse(
            ((earlyPullsCount / validPityFiveStars.length) * 100.0)
                .toStringAsFixed(1),
          )
        : 0.0;

    final streaks = FiftyFiftyStreaks(
      longestWinStreak: maxWinStreak,
      longestLossStreak: maxLossStreak,
      currentStreak: currentWins > 0 ? currentWins : -currentLosses,
      earlyPullsCount: earlyPullsCount,
      earlyPullsPercentage: earlyPct,
    );

    // 7. Mystic Habits (Hours & Days) — Converted to local time for human behavioral habits
    MysticHabitsInfo mysticHabits = MysticHabitsInfo.empty();
    if (fiveStars.isNotEmpty) {
      // Hour slots for 5★
      final hourSlots = <MysticHourSlot, int>{
        MysticHourSlot.overnight: 0,
        MysticHourSlot.morning: 0,
        MysticHourSlot.afternoon: 0,
        MysticHourSlot.evening: 0,
      };

      final dayOfWeekCounts = <int, int>{}; // 1 = Monday, 7 = Sunday

      for (final w in fiveStars) {
        final serverTime = w.time.toUtc().add(
          Duration(hours: serverUtcOffsetHours),
        );
        final hour = serverTime.hour;
        if (hour < 6) {
          hourSlots[MysticHourSlot.overnight] =
              hourSlots[MysticHourSlot.overnight]! + 1;
        } else if (hour < 12) {
          hourSlots[MysticHourSlot.morning] =
              hourSlots[MysticHourSlot.morning]! + 1;
        } else if (hour < 18) {
          hourSlots[MysticHourSlot.afternoon] =
              hourSlots[MysticHourSlot.afternoon]! + 1;
        } else {
          hourSlots[MysticHourSlot.evening] =
              hourSlots[MysticHourSlot.evening]! + 1;
        }

        final weekday = serverTime.weekday;
        dayOfWeekCounts[weekday] = (dayOfWeekCounts[weekday] ?? 0) + 1;
      }

      var topSlot = MysticHourSlot.evening;
      var maxSlotCount = 0;
      hourSlots.forEach((slot, count) {
        if (count > maxSlotCount) {
          maxSlotCount = count;
          topSlot = slot;
        }
      });

      var topDay = 7;
      var maxDayCount = 0;
      dayOfWeekCounts.forEach((day, count) {
        if (count > maxDayCount) {
          maxDayCount = count;
          topDay = day;
        }
      });

      // Flood Day: Day with highest wishes of all time (local calendar day)
      final dailyWishes = <String, int>{};
      final dailyDates = <String, DateTime>{};
      final dayFormat = DateFormat('yyyy-MM-dd');

      for (final w in sortedWishes) {
        final serverTime = w.time.toUtc().add(
          Duration(hours: serverUtcOffsetHours),
        );
        final key = dayFormat.format(serverTime);
        dailyWishes[key] = (dailyWishes[key] ?? 0) + 1;
        dailyDates[key] = serverTime;
      }

      var maxFloodCount = 0;
      DateTime? floodDayDate;
      dailyWishes.forEach((key, count) {
        if (count > maxFloodCount) {
          maxFloodCount = count;
          floodDayDate = dailyDates[key];
        }
      });

      final slotPct = double.parse(
        ((maxSlotCount / fiveStars.length) * 100.0).toStringAsFixed(1),
      );

      mysticHabits = MysticHabitsInfo(
        peakHourSlot: topSlot,
        peakHourCount: maxSlotCount,
        peakHourPercentage: slotPct,
        luckiestWeekday: topDay,
        luckiestDayCount: maxDayCount,
        floodDay: floodDayDate,
        floodDayCount: maxFloodCount,
      );
    }

    // 8. Primogem Economy
    final totalPrimogems = sortedWishes.length * 160;
    final welkinEquiv = (totalPrimogems / 3000).round();

    final charBannerWishes = sortedWishes
        .where(
          (w) =>
              w.bannerType == BannerType.characterEvent ||
              w.gachaType == '301' ||
              w.gachaType == '400',
        )
        .toList();

    bool isPromotionalFiveStar(Wish w) {
      if (w.rarity != 5) return false;
      return w.featuredStatus == FeaturedStatus.featured ||
          w.acquisitionContext == AcquisitionContext.nonGuaranteedFeatured ||
          w.acquisitionContext == AcquisitionContext.guaranteed ||
          (w.acquisitionContext == AcquisitionContext.unknown &&
              (w.result == WishResult.featured ||
                  w.result == WishResult.guaranteed));
    }

    final promotionalFiveStars = charBannerWishes
        .where(isPromotionalFiveStar)
        .length;

    // Completed promotional cost: exclude in-progress pity pulls after the last promotional 5★
    final lastPromoIndex = charBannerWishes.lastIndexWhere(
      isPromotionalFiveStar,
    );
    final completedCharWishes = lastPromoIndex != -1 ? lastPromoIndex + 1 : 0;

    final avgPromoPulls = promotionalFiveStars > 0
        ? double.parse(
            (completedCharWishes / promotionalFiveStars).toStringAsFixed(1),
          )
        : 0.0;
    final avgPromoCost = (avgPromoPulls * 160).round();

    final economy = PrimogemEconomyInfo(
      totalPrimogems: totalPrimogems,
      welkinMoonEquivalent: welkinEquiv,
      avgPromotionalCostPrimogems: avgPromoCost,
      avgPromotionalPulls: avgPromoPulls,
      totalPromotionalFiveStars: promotionalFiveStars,
    );

    // 9. Determine Player Title
    final winRate = _computeWinRate(fiveStars);
    final avgPity = validPityFiveStars.isNotEmpty
        ? validPityFiveStars.fold<int>(0, (sum, w) => sum + w.pity) /
              validPityFiveStars.length
        : 0.0;

    final playerTitle = _evaluatePlayerTitle(
      totalFiveStars: fiveStars.length,
      winRate: winRate,
      avgPity: avgPity,
      earlyRate: earlyPct,
      maxPity: extremes.hardest?.pity ?? 0,
    );

    return CuriousInsightsData(
      playerTitle: playerTitle,
      nemesis: nemesis,
      mostRepeatedFourStar: mostRepeatedFourStar,
      kingOfThreeStarWeapons: kingOfThreeStarWeapons,
      favoriteFourStarWeapon: favoriteFourStarWeapon,
      extremes: extremes,
      streaks: streaks,
      mysticHabits: mysticHabits,
      economy: economy,
      hasEnoughData: fiveStars.isNotEmpty || sortedWishes.length >= 10,
    );
  }

  double _computeWinRate(List<Wish> fiveStars) {
    int wins = 0;
    int losses = 0;
    for (final w in fiveStars) {
      if (w.bannerType == BannerType.characterEvent ||
          w.gachaType == '301' ||
          w.gachaType == '400') {
        if (w.acquisitionContext == AcquisitionContext.nonGuaranteedFeatured ||
            (w.acquisitionContext == AcquisitionContext.unknown &&
                w.result == WishResult.featured)) {
          wins++;
        } else if (w.acquisitionContext == AcquisitionContext.offBannerLoss ||
            (w.acquisitionContext == AcquisitionContext.unknown &&
                w.result == WishResult.offBanner)) {
          losses++;
        }
      }
    }
    final total = wins + losses;
    return total > 0 ? (wins / total) * 100.0 : -1.0;
  }

  PlayerTitleInfo _evaluatePlayerTitle({
    required int totalFiveStars,
    required double winRate,
    required double avgPity,
    required double earlyRate,
    required int maxPity,
  }) {
    if (totalFiveStars < 2) {
      return PlayerTitleInfo(
        kind: PlayerTitleKind.noviceExplorer,
        icon: Icons.explore_outlined,
        tone: PlayerTitleTone.neutral,
      );
    }

    if (winRate >= 60.0 && avgPity <= 72.0) {
      return PlayerTitleInfo(
        kind: PlayerTitleKind.celestiaChosen,
        icon: Icons.auto_awesome,
        tone: PlayerTitleTone.gold,
      );
    }

    if ((winRate >= 0 && winRate <= 38.0) || avgPity >= 77.0) {
      return PlayerTitleInfo(
        kind: PlayerTitleKind.honoraryBennett,
        icon: Icons.local_fire_department,
        tone: PlayerTitleTone.danger,
      );
    }

    if (earlyRate >= 30.0) {
      return PlayerTitleInfo(
        kind: PlayerTitleKind.earlyPityMaster,
        icon: Icons.bolt,
        tone: PlayerTitleTone.success,
      );
    }

    if (maxPity >= 84) {
      return PlayerTitleInfo(
        kind: PlayerTitleKind.hardPityVip,
        icon: Icons.shield_outlined,
        tone: PlayerTitleTone.warning,
      );
    }

    return PlayerTitleInfo(
      kind: PlayerTitleKind.destinyTraveler,
      icon: Icons.stars_rounded,
      tone: PlayerTitleTone.goldLight,
    );
  }
}
