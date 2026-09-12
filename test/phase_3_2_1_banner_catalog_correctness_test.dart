import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/reference/banner_catalog.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/pity_status.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/services/guarantee_calculator.dart';
import 'package:gachy/domain/services/pity_calculator.dart';
import 'package:gachy/domain/services/radiance_calculator.dart';
import 'package:gachy/domain/services/statistics_calculator.dart';

void main() {
  group('Phase 3.2.1 - Time-Aware Banner Catalog Transitions', () {
    test('Yumemizuki Mizuki: Featured in 5.4, Standard starting 5.5 (March 26, 2025)', () {
      final dateDuring54 = DateTime.utc(2025, 2, 20);
      final dateAfter55 = DateTime.utc(2025, 4, 1);
      final userPullDate = DateTime.utc(2026, 5, 28);

      // In 5.4, Mizuki is promotional, NOT standard
      expect(
        BannerCatalog.isStandardAt('Yumemizuki Mizuki', dateDuring54),
        isFalse,
      );
      expect(
        BannerCatalog.isPromotionalAt('Yumemizuki Mizuki', dateDuring54),
        isTrue,
      );

      // In 5.5+ and 2026, Mizuki is in the standard pool
      expect(
        BannerCatalog.isStandardAt('Yumemizuki Mizuki', dateAfter55),
        isTrue,
      );
      expect(
        BannerCatalog.isStandardAt('Yumemizuki Mizuki', userPullDate),
        isTrue,
      );

      // Outcome resolution during 5.4
      final wishIn54 = Wish(
        id: 'm1',
        accountId: 'acc1',
        time: dateDuring54,
        itemName: 'Yumemizuki Mizuki',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: dateDuring54,
      );
      final outcome54 = BannerCatalog.resolveOutcome(
        wish: wishIn54,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(outcome54.featuredStatus, FeaturedStatus.featured);
      expect(
        outcome54.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );

      // Outcome resolution in 2026 (off-banner 50/50 loss)
      final wishIn2026 = Wish(
        id: 'm2',
        accountId: 'acc1',
        time: userPullDate,
        itemName: 'Yumemizuki Mizuki',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: userPullDate,
      );
      final outcome2026 = BannerCatalog.resolveOutcome(
        wish: wishIn2026,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(outcome2026.featuredStatus, FeaturedStatus.offBanner);
      expect(outcome2026.acquisitionContext, AcquisitionContext.offBannerLoss);
    });

    test(
      'Tighnari: Featured in 3.0, Standard starting 3.1 (September 28, 2022)',
      () {
        final dateDuring30 = DateTime.utc(2022, 9, 1);
        final dateAfter31 = DateTime.utc(2022, 10, 15);

        expect(BannerCatalog.isStandardAt('Tighnari', dateDuring30), isFalse);
        expect(BannerCatalog.isStandardAt('Tighnari', dateAfter31), isTrue);

        final wishIn30 = Wish(
          id: 't1',
          accountId: 'acc1',
          time: dateDuring30,
          itemName: 'Tighnari',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 78,
          createdAt: dateDuring30,
        );
        expect(
          BannerCatalog.resolveOutcome(
            wish: wishIn30,
            priorGuarantee: GuaranteeState.notGuaranteed,
          ).featuredStatus,
          FeaturedStatus.featured,
        );

        final wishIn31 = Wish(
          id: 't2',
          accountId: 'acc1',
          time: dateAfter31,
          itemName: 'Tighnari',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 79,
          createdAt: dateAfter31,
        );
        expect(
          BannerCatalog.resolveOutcome(
            wish: wishIn31,
            priorGuarantee: GuaranteeState.notGuaranteed,
          ).featuredStatus,
          FeaturedStatus.offBanner,
        );
      },
    );

    test('Dehya: Featured in 3.5, Standard starting 3.6 (April 12, 2023)', () {
      final dateDuring35 = DateTime.utc(2023, 3, 10);
      final dateAfter36 = DateTime.utc(2023, 5, 1);

      expect(BannerCatalog.isStandardAt('Dehya', dateDuring35), isFalse);
      expect(BannerCatalog.isStandardAt('Dehya', dateAfter36), isTrue);

      final wishIn35 = Wish(
        id: 'd1',
        accountId: 'acc1',
        time: dateDuring35,
        itemName: 'Dehya',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 74,
        createdAt: dateDuring35,
      );
      expect(
        BannerCatalog.resolveOutcome(
          wish: wishIn35,
          priorGuarantee: GuaranteeState.notGuaranteed,
        ).featuredStatus,
        FeaturedStatus.featured,
      );

      final wishIn36 = Wish(
        id: 'd2',
        accountId: 'acc1',
        time: dateAfter36,
        itemName: 'Dehya',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 80,
        createdAt: dateAfter36,
      );
      expect(
        BannerCatalog.resolveOutcome(
          wish: wishIn36,
          priorGuarantee: GuaranteeState.notGuaranteed,
        ).featuredStatus,
        FeaturedStatus.offBanner,
      );
    });

    test('Keqing: Featured exclusively in 1.3 (Feb 17 - Mar 2, 2021)', () {
      final dateIn13 = DateTime.utc(2021, 2, 20);
      final dateOther = DateTime.utc(2023, 1, 1);

      expect(BannerCatalog.isPromotionalAt('Keqing', dateIn13), isTrue);
      expect(BannerCatalog.isStandardAt('Keqing', dateIn13), isFalse);

      expect(BannerCatalog.isPromotionalAt('Keqing', dateOther), isFalse);
      expect(BannerCatalog.isStandardAt('Keqing', dateOther), isTrue);
    });
  });

  group('Phase 3.2.1 - Multi-Dimensional Wish Outcomes & Uncertainty Propagation', () {
    const pityCalc = PityCalculator();
    const guaranteeCalc = GuaranteeCalculator();

    test('First visible 5★ featured pull has AcquisitionContext.unknown without prior guarantee', () {
      final wishes = <Wish>[
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime.utc(2024, 1, 1),
          itemName: 'Neuvillette',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 76,
          createdAt: DateTime.utc(2024, 1, 1),
        ),
      ];

      final res = pityCalc.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      final updatedWish = res.wishesWithCalculatedPity.first;
      expect(updatedWish.featuredStatus, FeaturedStatus.featured);
      expect(updatedWish.acquisitionContext, AcquisitionContext.unknown);
      expect(updatedWish.result, WishResult.unknown);

      final gState = guaranteeCalc.determineGuaranteeState(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );
      expect(gState, GuaranteeState.notGuaranteed);
    });

    test('First visible 5★ off-banner pull deterministically establishes subsequent guarantee', () {
      final wishes = <Wish>[
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime.utc(2024, 1, 1),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 76,
          createdAt: DateTime.utc(2024, 1, 1),
        ),
      ];

      final res = pityCalc.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      final updatedWish = res.wishesWithCalculatedPity.first;
      expect(updatedWish.featuredStatus, FeaturedStatus.offBanner);
      expect(updatedWish.acquisitionContext, AcquisitionContext.offBannerLoss);
      expect(updatedWish.result, WishResult.offBanner);

      final gState = guaranteeCalc.determineGuaranteeState(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );
      expect(gState, GuaranteeState.guaranteed);
    });

    test('Explicit answer resolves an ambiguous first featured weapon and survives recalculation', () {
      final pulledAt = DateTime.utc(2026, 7, 22);
      final wishes = <Wish>[
        Wish(
          id: 'weapon-win',
          accountId: 'acc1',
          externalWishId: 'official-weapon-win',
          time: pulledAt,
          itemName: 'Nocturno tras el Velo',
          itemType: WishItemType.weapon,
          rarity: 5,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          source: WishSource.automatic,
          pity: 45,
          result: WishResult.featured,
          createdAt: pulledAt,
        ),
      ];

      final resolved = pityCalc
          .calculatePityChain(
            wishesChronologicalAscending: wishes,
            bannerType: BannerType.weaponEvent,
          )
          .wishesWithCalculatedPity
          .single;

      expect(resolved.featuredStatus, FeaturedStatus.featured);
      expect(
        resolved.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );
      expect(resolved.result, WishResult.featured);
    });

    test(
      'Explicit guarantee answer resolves an ambiguous first featured weapon',
      () {
        final pulledAt = DateTime.utc(2026, 7, 22);
        final resolved = pityCalc
            .calculatePityChain(
              wishesChronologicalAscending: [
                Wish(
                  id: 'weapon-guaranteed',
                  accountId: 'acc1',
                  externalWishId: 'official-weapon-guaranteed',
                  time: pulledAt,
                  itemName: 'Nocturno tras el Velo',
                  itemType: WishItemType.weapon,
                  rarity: 5,
                  gachaType: '302',
                  bannerType: BannerType.weaponEvent,
                  source: WishSource.automatic,
                  pity: 45,
                  result: WishResult.guaranteed,
                  createdAt: pulledAt,
                ),
              ],
              bannerType: BannerType.weaponEvent,
            )
            .wishesWithCalculatedPity
            .single;

        expect(resolved.featuredStatus, FeaturedStatus.featured);
        expect(resolved.acquisitionContext, AcquisitionContext.guaranteed);
        expect(resolved.result, WishResult.guaranteed);
      },
    );

    test(
      'Subsequent pulls after off-banner loss correctly resolve as guaranteed',
      () {
        final wishes = <Wish>[
          Wish(
            id: 'w1',
            accountId: 'acc1',
            time: DateTime.utc(2024, 1, 1),
            itemName: 'Mona',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 76,
            createdAt: DateTime.utc(2024, 1, 1),
          ),
          Wish(
            id: 'w2',
            accountId: 'acc1',
            time: DateTime.utc(2024, 1, 15),
            itemName: 'Columbina',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 77,
            createdAt: DateTime.utc(2024, 1, 15),
          ),
        ];

        final res = pityCalc.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );

        final columbina = res.wishesWithCalculatedPity[1];
        expect(columbina.featuredStatus, FeaturedStatus.featured);
        expect(columbina.acquisitionContext, AcquisitionContext.guaranteed);
        expect(columbina.result, WishResult.guaranteed);

        final gState = guaranteeCalc.determineGuaranteeState(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );
        expect(gState, GuaranteeState.notGuaranteed);
      },
    );
  });

  group('Phase 3.2.1 - Conservative Radiance & 50/50 Win Rate Correctness', () {
    const radianceCalc = RadianceCalculator();
    const statsCalc = StatisticsCalculator();

    test(
      'Radiance skips guaranteed pulls and counts consecutive losses correctly',
      () {
        final wishes = <Wish>[
          Wish(
            id: 'w1',
            accountId: 'acc1',
            time: DateTime.utc(2026, 1, 1),
            itemName: 'Mona',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            acquisitionContext: AcquisitionContext.offBannerLoss,
            pity: 76,
            createdAt: DateTime.utc(2026, 1, 1),
          ),
          Wish(
            id: 'w2',
            accountId: 'acc1',
            time: DateTime.utc(2026, 1, 2),
            itemName: 'Columbina',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            acquisitionContext: AcquisitionContext.guaranteed,
            pity: 75,
            createdAt: DateTime.utc(2026, 1, 2),
          ),
          Wish(
            id: 'w3',
            accountId: 'acc1',
            time: DateTime.utc(2026, 1, 3),
            itemName: 'Qiqi',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            acquisitionContext: AcquisitionContext.offBannerLoss,
            pity: 78,
            createdAt: DateTime.utc(2026, 1, 3),
          ),
        ];

        final rad = radianceCalc.evaluateRadiance(
          characterFiveStarsChronological: wishes,
        );
        expect(rad.state, RadianceState.normal);
        expect(rad.lossStreak, 2);
      },
    );

    test('Statistics excludes guaranteed and unknown pulls from 50/50 win-rate calculation', () {
      final wishes = <Wish>[
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime.utc(2026, 1, 1),
          itemName: 'Unknown Pull',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          acquisitionContext: AcquisitionContext.unknown,
          pity: 50,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
        Wish(
          id: 'w2',
          accountId: 'acc1',
          time: DateTime.utc(2026, 1, 2),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          acquisitionContext: AcquisitionContext.offBannerLoss,
          pity: 76,
          createdAt: DateTime.utc(2026, 1, 2),
        ),
        Wish(
          id: 'w3',
          accountId: 'acc1',
          time: DateTime.utc(2026, 1, 3),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          acquisitionContext: AcquisitionContext.guaranteed,
          pity: 77,
          createdAt: DateTime.utc(2026, 1, 3),
        ),
        Wish(
          id: 'w4',
          accountId: 'acc1',
          time: DateTime.utc(2026, 1, 4),
          itemName: 'Odette',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          acquisitionContext: AcquisitionContext.nonGuaranteedFeatured,
          pity: 74,
          createdAt: DateTime.utc(2026, 1, 4),
        ),
      ];

      final stats = statsCalc.computeStatistics(wishes);
      expect(stats.totalFiveStars, 4);
      expect(stats.fiftyFiftyWins, 1);
      expect(stats.fiftyFiftyLosses, 1);
      expect(stats.winRatePercentage, 50.0);
    });
  });

  group('Phase 3.2.1 - Real User Account 14 Pulls Reconciliation', () {
    const pityCalc = PityCalculator();
    const guaranteeCalc = GuaranteeCalculator();
    const radianceCalc = RadianceCalculator();
    const statsCalc = StatisticsCalculator();

    final realCharacterFiveStars = <Wish>[
      Wish(
        id: 'p1',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 1, 9, 5, 26, 42),
        itemName: 'Diluc',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: DateTime.utc(2026, 1, 9, 5, 26, 42),
      ),
      Wish(
        id: 'p2',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 1, 9, 5, 39, 28),
        itemName: 'Varesa',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 21,
        createdAt: DateTime.utc(2026, 1, 9, 5, 39, 28),
      ),
      Wish(
        id: 'p3',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 1, 14, 5, 58, 5),
        itemName: 'Keching',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 77,
        createdAt: DateTime.utc(2026, 1, 14, 5, 58, 5),
      ),
      Wish(
        id: 'p4',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 2, 4, 1, 4, 1),
        itemName: 'Zibai',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 78,
        createdAt: DateTime.utc(2026, 2, 4, 1, 4, 1),
      ),
      Wish(
        id: 'p5',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 2, 4, 6, 28, 25),
        itemName: 'Neuvillette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 70,
        createdAt: DateTime.utc(2026, 2, 4, 6, 28, 25),
      ),
      Wish(
        id: 'p6',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 2, 15, 7, 17, 59),
        itemName: 'Neuvillette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 70,
        createdAt: DateTime.utc(2026, 2, 15, 7, 17, 59),
      ),
      Wish(
        id: 'p7',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 2, 17, 0, 29, 13),
        itemName: 'Qiqi',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 12,
        createdAt: DateTime.utc(2026, 2, 17, 0, 29, 13),
      ),
      Wish(
        id: 'p8',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 3, 18, 4, 58, 17),
        itemName: 'Skirk',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 81,
        createdAt: DateTime.utc(2026, 3, 18, 4, 58, 17),
      ),
      Wish(
        id: 'p9',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 3, 18, 6, 57, 24),
        itemName: 'Skirk',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 7,
        createdAt: DateTime.utc(2026, 3, 18, 6, 57, 24),
      ),
      Wish(
        id: 'p10',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 4, 2, 2, 40, 12),
        itemName: 'Mona',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 74,
        createdAt: DateTime.utc(2026, 4, 2, 2, 40, 12),
      ),
      Wish(
        id: 'p11',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 4, 14, 4, 59, 24),
        itemName: 'Linnéa',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 58,
        createdAt: DateTime.utc(2026, 4, 14, 4, 59, 24),
      ),
      Wish(
        id: 'p12',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 5, 28, 9, 9, 50),
        itemName: 'Yumemizuki Mizuki',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: DateTime.utc(2026, 5, 28, 9, 9, 50),
      ),
      Wish(
        id: 'p13',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 7, 22, 2, 20, 40),
        itemName: 'Colombina',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 77,
        createdAt: DateTime.utc(2026, 7, 22, 2, 20, 40),
      ),
      Wish(
        id: 'p14',
        accountId: 'real_acc',
        time: DateTime.utc(2026, 8, 12, 3, 49, 34),
        itemName: 'Odette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 74,
        createdAt: DateTime.utc(2026, 8, 12, 3, 49, 34),
      ),
    ];

    test(
      'Pity chain resolves all 14 5★ with Yumemizuki Mizuki as off-banner loss',
      () {
        final res = pityCalc.calculatePityChain(
          wishesChronologicalAscending: realCharacterFiveStars,
          bannerType: BannerType.characterEvent,
        );

        final wishes = res.wishesWithCalculatedPity;
        expect(wishes.length, 14);

        // 1. Diluc -> offBannerLoss
        expect(wishes[0].acquisitionContext, AcquisitionContext.offBannerLoss);
        // 2. Varesa -> guaranteed
        expect(wishes[1].acquisitionContext, AcquisitionContext.guaranteed);
        // 3. Keching -> offBannerLoss
        expect(wishes[2].acquisitionContext, AcquisitionContext.offBannerLoss);
        // 4. Zibai -> guaranteed
        expect(wishes[3].acquisitionContext, AcquisitionContext.guaranteed);
        // 5. Neuvillette -> nonGuaranteedFeatured (won 50/50!)
        expect(
          wishes[4].acquisitionContext,
          AcquisitionContext.nonGuaranteedFeatured,
        );
        // 6. Neuvillette -> nonGuaranteedFeatured (won 50/50!)
        expect(
          wishes[5].acquisitionContext,
          AcquisitionContext.nonGuaranteedFeatured,
        );
        // 7. Qiqi -> offBannerLoss
        expect(wishes[6].acquisitionContext, AcquisitionContext.offBannerLoss);
        // 8. Skirk -> guaranteed
        expect(wishes[7].acquisitionContext, AcquisitionContext.guaranteed);
        // 9. Skirk -> nonGuaranteedFeatured (won 50/50!)
        expect(
          wishes[8].acquisitionContext,
          AcquisitionContext.nonGuaranteedFeatured,
        );
        // 10. Mona -> offBannerLoss
        expect(wishes[9].acquisitionContext, AcquisitionContext.offBannerLoss);
        // 11. Linnéa -> guaranteed
        expect(wishes[10].acquisitionContext, AcquisitionContext.guaranteed);
        // 12. Yumemizuki Mizuki -> offBannerLoss (lost 50/50!)
        expect(wishes[11].acquisitionContext, AcquisitionContext.offBannerLoss);
        // 13. Colombina -> guaranteed (consumed guarantee from Mizuki)
        expect(wishes[12].acquisitionContext, AcquisitionContext.guaranteed);
        // 14. Odette -> nonGuaranteedFeatured (won 50/50!)
        expect(
          wishes[13].acquisitionContext,
          AcquisitionContext.nonGuaranteedFeatured,
        );

        final gState = guaranteeCalc.determineGuaranteeState(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );
        expect(gState, GuaranteeState.notGuaranteed);

        final rad = radianceCalc.evaluateRadiance(
          characterFiveStarsChronological: wishes,
        );
        expect(rad.state, RadianceState.normal);
        expect(rad.lossStreak, 0);

        final stats = statsCalc.computeStatistics(wishes);
        expect(
          stats.fiftyFiftyWins,
          4,
        ); // Neuvillette, Neuvillette, Skirk, Odette
        expect(stats.fiftyFiftyLosses, 5); // Diluc, Keqing, Qiqi, Mona, Mizuki
        expect(stats.winRatePercentage, 44.4);
      },
    );
  });
}
