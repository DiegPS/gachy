import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/statistics_calculator.dart';

void main() {
  group('StatisticsCalculator Tests', () {
    const calculator = StatisticsCalculator();

    test('Empty wish history yields empty StatisticsData with 0 counts', () {
      final stats = calculator.computeStatistics([]);
      expect(stats.totalWishes, 0);
      expect(stats.totalFiveStars, 0);
      expect(stats.totalFourStars, 0);
      expect(stats.averageFiveStarPity, 0.0);
      expect(stats.medianPity, 0);
      expect(stats.fiftyFiftyWins, 0);
      expect(stats.fiftyFiftyLosses, 0);
      expect(stats.winRatePercentage, 0.0);
      expect(stats.distributionBuckets.length, 7);
    });

    test('Calculates average, median, earliest, and latest pity correctly', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          result: WishResult.featured,
          pity: 30,
          createdAt: DateTime(2026, 1, 1),
        ),
        Wish(
          id: 'w2',
          accountId: 'acc1',
          time: DateTime(2026, 1, 2),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          result: WishResult.offBanner,
          pity: 76,
          createdAt: DateTime(2026, 1, 2),
        ),
        Wish(
          id: 'w3',
          accountId: 'acc1',
          time: DateTime(2026, 1, 3),
          itemName: 'Arlecchino',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          result: WishResult.featured,
          pity: 80,
          createdAt: DateTime(2026, 1, 3),
        ),
      ];

      final stats = calculator.computeStatistics(wishes);
      expect(stats.totalWishes, 3);
      expect(stats.totalFiveStars, 3);
      // Avg: (30 + 76 + 80) / 3 = 186 / 3 = 62.0
      expect(stats.averageFiveStarPity, 62.0);
      // Sorted: 30, 76, 80 -> median is 76
      expect(stats.medianPity, 76);
      expect(stats.earliestFiveStar, 30);
      expect(stats.latestFiveStar, 80);
      // 2 wins (Columbina, Arlecchino), 1 loss (Mona)
      expect(stats.fiftyFiftyWins, 2);
      expect(stats.fiftyFiftyLosses, 1);
      // Win rate: 2 / 3 * 100 = 66.7%
      expect(stats.winRatePercentage, 66.7);
    });

    test('Populates distribution buckets and banner breakdown', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 15, // bucket 1-20
          createdAt: DateTime(2026, 1, 1),
        ),
        Wish(
          id: 'w2',
          accountId: 'acc1',
          time: DateTime(2026, 1, 2),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 78, // bucket 76-80
          createdAt: DateTime(2026, 1, 2),
        ),
        Wish(
          id: 'w3',
          accountId: 'acc1',
          time: DateTime(2026, 1, 3),
          itemName: 'Sacrificial Sword',
          itemType: WishItemType.weapon,
          rarity: 4,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          source: WishSource.automatic,
          pity: 8,
          createdAt: DateTime(2026, 1, 3),
        ),
      ];

      final stats = calculator.computeStatistics(wishes);
      expect(stats.distributionBuckets[0].label, '1–20');
      expect(stats.distributionBuckets[0].count, 1);
      expect(stats.distributionBuckets[5].label, '76–80');
      expect(stats.distributionBuckets[5].count, 1);

      // Character banner has 2 wishes, Weapon banner has 1 wish
      final charStat = stats.bannerStatistics.firstWhere(
        (b) => b.bannerType == BannerType.characterEvent,
      );
      expect(charStat.totalWishes, 2);
      expect(charStat.fiveStarCount, 2);

      final weaponStat = stats.bannerStatistics.firstWhere(
        (b) => b.bannerType == BannerType.weaponEvent,
      );
      expect(weaponStat.totalWishes, 1);
      expect(weaponStat.fourStarCount, 1);
    });
  });
}
