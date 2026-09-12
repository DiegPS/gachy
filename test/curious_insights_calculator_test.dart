import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/curious_insights.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/services/curious_insights_calculator.dart';

void main() {
  group('CuriousInsightsCalculator Tests', () {
    const calculator = CuriousInsightsCalculator();

    test(
      'Empty wish list returns empty CuriousInsightsData safely without errors',
      () {
        final data = calculator.compute([]);
        expect(data.hasEnoughData, isFalse);
        expect(data.playerTitle.kind, PlayerTitleKind.noviceExplorer);
        expect(data.nemesis, isNull);
        expect(data.mostRepeatedFourStar, isNull);
        expect(data.kingOfThreeStarWeapons, isNull);
        expect(data.extremes.luckiest, isNull);
        expect(data.streaks.longestWinStreak, 0);
        expect(data.economy.totalPrimogems, 0);
      },
    );

    test('Identifies Nemesis, C6 overflow and 3★ weapon correctly', () {
      final now = DateTime(2026, 3, 1, 14, 30);
      final wishes = <Wish>[
        // 5★ off-banner losses: 2 Qiqis, 1 Diluc
        Wish(
          id: '1',
          accountId: 'acc',
          time: now.add(const Duration(days: 1)),
          itemName: 'Qiqi',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 75,
          gachaType: '301',
          result: WishResult.offBanner,
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
        Wish(
          id: '2',
          accountId: 'acc',
          time: now.add(const Duration(days: 2)),
          itemName: 'Qiqi',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 78,
          gachaType: '301',
          result: WishResult.offBanner,
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
        Wish(
          id: '3',
          accountId: 'acc',
          time: now.add(const Duration(days: 3)),
          itemName: 'Diluc',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 80,
          gachaType: '301',
          result: WishResult.offBanner,
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
        // 4★ characters: 9 Xiangling (C6 is 7, so +2 above C6)
        for (int i = 0; i < 9; i++)
          Wish(
            id: 'x_$i',
            accountId: 'acc',
            time: now.add(Duration(hours: i)),
            itemName: 'Xiangling',
            itemType: WishItemType.character,
            rarity: 4,
            pity: 10,
            gachaType: '301',
            result: WishResult.notApplicable,
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
        // 3★ weapon: 15 Debate Clubs
        for (int i = 0; i < 15; i++)
          Wish(
            id: 'd_$i',
            accountId: 'acc',
            time: now.add(Duration(minutes: i)),
            itemName: 'Garrote del Debate',
            itemType: WishItemType.weapon,
            rarity: 3,
            pity: 1,
            gachaType: '301',
            result: WishResult.notApplicable,
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
      ];

      final data = calculator.compute(wishes);

      expect(data.hasEnoughData, isTrue);
      // Nemesis
      expect(data.nemesis, isNotNull);
      expect(data.nemesis!.itemName, 'Qiqi');
      expect(data.nemesis!.count, 2);
      expect(data.nemesis!.percentageOfLosses, closeTo(66.7, 0.1));

      // 4★ Character
      expect(data.mostRepeatedFourStar, isNotNull);
      expect(data.mostRepeatedFourStar!.itemName, 'Xiangling');
      expect(data.mostRepeatedFourStar!.count, 9);
      expect(data.mostRepeatedFourStar!.copiesAboveC6, 2);

      // 3★ Weapon
      expect(data.kingOfThreeStarWeapons, isNotNull);
      expect(data.kingOfThreeStarWeapons!.itemName, 'Garrote del Debate');
      expect(data.kingOfThreeStarWeapons!.count, 15);

      // Extremes
      expect(data.extremes.luckiest!.pity, 75);
      expect(data.extremes.hardest!.pity, 80);
    });

    test('Tracks winning streaks, early pulls and economy', () {
      final now = DateTime(2026, 4, 1, 10, 0);
      final wishes = <Wish>[
        // 3 featured wins in a row, with 1 early pull (pity 12)
        Wish(
          id: 'w1',
          accountId: 'acc',
          time: now.add(const Duration(days: 1)),
          itemName: 'Nahida',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 12, // Early!
          gachaType: '301',
          result: WishResult.featured,
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
        Wish(
          id: 'w2',
          accountId: 'acc',
          time: now.add(const Duration(days: 2)),
          itemName: 'Furina',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 70, // Early!
          gachaType: '301',
          result: WishResult.featured,
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
        Wish(
          id: 'w3',
          accountId: 'acc',
          time: now.add(const Duration(days: 3)),
          itemName: 'Raiden Shogun',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 76,
          gachaType: '301',
          result: WishResult.featured,
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
      ];

      final data = calculator.compute(wishes);

      expect(data.streaks.longestWinStreak, 3);
      expect(data.streaks.earlyPullsCount, 2);
      expect(data.streaks.earlyPullsPercentage, closeTo(66.7, 0.1));
      expect(data.economy.totalPrimogems, 3 * 160);
      expect(data.extremes.luckiest!.itemName, 'Nahida');
      expect(data.extremes.luckiest!.pity, 12);
    });

    test('counts a known featured item without fabricating a 50/50 win', () {
      final now = DateTime.utc(2026, 7, 22);
      final data = calculator.compute([
        Wish(
          id: 'first-visible-featured',
          accountId: 'acc',
          time: now,
          itemName: 'Colombina',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 45,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          result: WishResult.unknown,
          featuredStatus: FeaturedStatus.featured,
          acquisitionContext: AcquisitionContext.unknown,
          createdAt: now,
        ),
      ]);

      expect(data.economy.totalPromotionalFiveStars, 1);
      expect(data.streaks.longestWinStreak, 0);
    });

    test('Standard and Weapon banners do not contaminate Nemesis 50/50 calculations', () {
      final now = DateTime(2026, 4, 1, 12, 0);
      final wishes = <Wish>[
        // Standard banner 5★ (should NOT count as Nemesis 50/50 loss)
        Wish(
          id: 'std_1',
          accountId: 'acc',
          time: now.add(const Duration(days: 1)),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 76,
          gachaType: '200',
          bannerType: BannerType.standard,
          acquisitionContext: AcquisitionContext.notApplicable,
          result: WishResult.notApplicable,
          source: WishSource.automatic,
          createdAt: now,
        ),
        // Weapon banner 5★
        Wish(
          id: 'wep_1',
          accountId: 'acc',
          time: now.add(const Duration(days: 2)),
          itemName: 'Oración Perdida a los Vientos Sagrados',
          itemType: WishItemType.weapon,
          rarity: 5,
          pity: 65,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          acquisitionContext: AcquisitionContext.notApplicable,
          result: WishResult.notApplicable,
          source: WishSource.automatic,
          createdAt: now,
        ),
        // Only 1 real 50/50 loss on Character Event
        Wish(
          id: 'char_loss_1',
          accountId: 'acc',
          time: now.add(const Duration(days: 3)),
          itemName: 'Qiqi',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 77,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          acquisitionContext: AcquisitionContext.offBannerLoss,
          result: WishResult.offBanner,
          source: WishSource.automatic,
          createdAt: now,
        ),
      ];

      final data = calculator.compute(wishes);

      expect(data.nemesis, isNotNull);
      expect(data.nemesis!.itemName, 'Qiqi');
      expect(data.nemesis!.count, 1);
      expect(data.nemesis!.percentageOfLosses, 100.0);
    });

    test('Extremes of fate returns null when only 1 5★ exists (no self-comparison)', () {
      final now = DateTime(2026, 4, 1, 12, 0);
      final wishes = <Wish>[
        Wish(
          id: 'single_5star',
          accountId: 'acc',
          time: now,
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 76,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          createdAt: now,
        ),
      ];

      final data = calculator.compute(wishes);

      // Must not compare a single 5-star against itself
      expect(data.extremes.luckiest, isNull);
      expect(data.extremes.hardest, isNull);
    });

    test(
      'Weapon banner uses 63 threshold for early pulls while character uses 74',
      () {
        final now = DateTime(2026, 4, 1, 12, 0);
        final wishes = <Wish>[
          // Weapon at 65 -> NOT early (soft pity starts at 63 on weapon)
          Wish(
            id: 'wep_late',
            accountId: 'acc',
            time: now.add(const Duration(days: 1)),
            itemName: 'Homa',
            itemType: WishItemType.weapon,
            rarity: 5,
            pity: 65,
            gachaType: '302',
            bannerType: BannerType.weaponEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
          // Weapon at 50 -> Early!
          Wish(
            id: 'wep_early',
            accountId: 'acc',
            time: now.add(const Duration(days: 2)),
            itemName: 'Aqua Simulacra',
            itemType: WishItemType.weapon,
            rarity: 5,
            pity: 50,
            gachaType: '302',
            bannerType: BannerType.weaponEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
          // Character at 70 -> Early (soft pity starts at 74 on character)
          Wish(
            id: 'char_early',
            accountId: 'acc',
            time: now.add(const Duration(days: 3)),
            itemName: 'Furina',
            itemType: WishItemType.character,
            rarity: 5,
            pity: 70,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
        ];

        final data = calculator.compute(wishes);

        // Only wep_early (50) and char_early (70) are early pulls. wep_late (65) is NOT.
        expect(data.streaks.earlyPullsCount, 2);
        expect(data.streaks.earlyPullsPercentage, closeTo(66.7, 0.1));
      },
    );

    test(
      'Tracks 50/50 loss streak correctly across guaranteed promotional pulls',
      () {
        final now = DateTime(2026, 4, 1, 12, 0);
        final wishes = <Wish>[
          // 1. Lose 50/50 to Mona
          Wish(
            id: '1',
            accountId: 'acc',
            time: now.add(const Duration(days: 1)),
            itemName: 'Mona',
            itemType: WishItemType.character,
            rarity: 5,
            pity: 78,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            acquisitionContext: AcquisitionContext.offBannerLoss,
            result: WishResult.offBanner,
            source: WishSource.automatic,
            createdAt: now,
          ),
          // 2. Guaranteed promotional pull (Nahida) - should NOT reset the loss streak!
          Wish(
            id: '2',
            accountId: 'acc',
            time: now.add(const Duration(days: 2)),
            itemName: 'Nahida',
            itemType: WishItemType.character,
            rarity: 5,
            pity: 75,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            acquisitionContext: AcquisitionContext.guaranteed,
            result: WishResult.guaranteed,
            source: WishSource.automatic,
            createdAt: now,
          ),
          // 3. Lose 50/50 to Diluc
          Wish(
            id: '3',
            accountId: 'acc',
            time: now.add(const Duration(days: 3)),
            itemName: 'Diluc',
            itemType: WishItemType.character,
            rarity: 5,
            pity: 80,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            acquisitionContext: AcquisitionContext.offBannerLoss,
            result: WishResult.offBanner,
            source: WishSource.automatic,
            createdAt: now,
          ),
          // 4. Guaranteed promotional pull (Furina)
          Wish(
            id: '4',
            accountId: 'acc',
            time: now.add(const Duration(days: 4)),
            itemName: 'Furina',
            itemType: WishItemType.character,
            rarity: 5,
            pity: 76,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            acquisitionContext: AcquisitionContext.guaranteed,
            result: WishResult.guaranteed,
            source: WishSource.automatic,
            createdAt: now,
          ),
        ];

        final data = calculator.compute(wishes);

        // Player lost 2 50/50s in a row (with required guarantees in between)
        expect(data.streaks.longestLossStreak, 2);
        expect(data.streaks.longestWinStreak, 0);
        expect(data.streaks.currentStreak, -2);
      },
    );

    test('Excludes in-progress ongoing pity pulls from completed average promotional cost', () {
      final now = DateTime(2026, 4, 1, 12, 0);
      final wishes = <Wish>[
        // Pull 1..74: 3★ and 4★ pulls
        for (int i = 1; i <= 74; i++)
          Wish(
            id: 'pull_$i',
            accountId: 'acc',
            time: now.add(Duration(minutes: i)),
            itemName: 'Garrote del Debate',
            itemType: WishItemType.weapon,
            rarity: 3,
            pity: i,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
        // Pull 75: 5★ Promotional pull (Nahida)
        Wish(
          id: 'nahida',
          accountId: 'acc',
          time: now.add(const Duration(minutes: 75)),
          itemName: 'Nahida',
          itemType: WishItemType.character,
          rarity: 5,
          pity: 75,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          acquisitionContext: AcquisitionContext.nonGuaranteedFeatured,
          result: WishResult.featured,
          source: WishSource.automatic,
          createdAt: now,
        ),
        // Ongoing pulls towards next 5★: 60 more pulls (pity currently at 60)
        for (int i = 76; i <= 135; i++)
          Wish(
            id: 'pull_$i',
            accountId: 'acc',
            time: now.add(Duration(minutes: i)),
            itemName: 'Garrote del Debate',
            itemType: WishItemType.weapon,
            rarity: 3,
            pity: i - 75,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
      ];

      final data = calculator.compute(wishes);

      // Total primogems spent on account: 135 * 160
      expect(data.economy.totalPrimogems, 135 * 160);
      // Completed promotional characters: 1
      expect(data.economy.totalPromotionalFiveStars, 1);
      // Average cost should be 75 pulls (12,000 protos), NOT inflated to 135 pulls!
      expect(data.economy.avgPromotionalPulls, 75.0);
      expect(data.economy.avgPromotionalCostPrimogems, 75 * 160);
    });

    test('Identifies favorite 4★ weapon correctly', () {
      final now = DateTime(2026, 4, 1, 12, 0);
      final wishes = <Wish>[
        for (int i = 0; i < 4; i++)
          Wish(
            id: 'fav_$i',
            accountId: 'acc',
            time: now.add(Duration(hours: i)),
            itemName: 'Espada de Favonius',
            itemType: WishItemType.weapon,
            rarity: 4,
            pity: 10,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
        for (int i = 0; i < 2; i++)
          Wish(
            id: 'widsith_$i',
            accountId: 'acc',
            time: now.add(Duration(hours: i + 10)),
            itemName: 'Sinfonía de los Merodeadores',
            itemType: WishItemType.weapon,
            rarity: 4,
            pity: 10,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            createdAt: now,
          ),
      ];

      final data = calculator.compute(wishes);

      expect(data.favoriteFourStarWeapon, isNotNull);
      expect(data.favoriteFourStarWeapon!.itemName, 'Espada de Favonius');
      expect(data.favoriteFourStarWeapon!.count, 4);
    });
  });
}
