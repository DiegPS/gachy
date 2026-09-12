import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/pity_status.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/services/pity_calculator.dart';

void main() {
  group('PityCalculator Tests', () {
    const calculator = PityCalculator();

    test('Empty wish list returns 0 pity', () {
      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: [],
        bannerType: BannerType.characterEvent,
      );
      expect(result.currentPity, 0);
      expect(result.fourStarPity, 0);
    });

    test('Calculates 5★ pity at 1 pull', () {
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
          pity: 0,
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      expect(result.currentPity, 0); // Reset after 5★
      expect(result.wishesWithCalculatedPity.first.pity, 1);
    });

    test('Calculates 5★ pity at hard pity 90', () {
      final List<Wish> wishes = [];
      for (int i = 1; i <= 89; i++) {
        wishes.add(
          Wish(
            id: 'w_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1).add(Duration(minutes: i)),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
        );
      }
      // 90th wish is 5★
      wishes.add(
        Wish(
          id: 'w_90',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1).add(const Duration(minutes: 90)),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 0,
          createdAt: DateTime(2026, 1, 1),
        ),
      );

      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      expect(result.currentPity, 0);
      expect(result.wishesWithCalculatedPity.last.pity, 90);
    });

    test('Calculates multiple 5★ pulls with independent reset', () {
      final List<Wish> wishes = [];
      // 30 pulls then 5★
      for (int i = 1; i <= 30; i++) {
        wishes.add(
          Wish(
            id: 'w_a_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 10, i),
            itemName: i == 30 ? 'Mona' : 'Slingshot',
            itemType: i == 30 ? WishItemType.character : WishItemType.weapon,
            rarity: i == 30 ? 5 : 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
        );
      }
      // 45 pulls then next 5★
      for (int i = 1; i <= 45; i++) {
        wishes.add(
          Wish(
            id: 'w_b_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 2, 10, i),
            itemName: i == 45 ? 'Columbina' : 'Slingshot',
            itemType: i == 45 ? WishItemType.character : WishItemType.weapon,
            rarity: i == 45 ? 5 : 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 2),
          ),
        );
      }
      // 10 pulls ongoing
      for (int i = 1; i <= 10; i++) {
        wishes.add(
          Wish(
            id: 'w_c_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 3, 10, i),
            itemName: 'Slingshot',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 3),
          ),
        );
      }

      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      expect(result.currentPity, 10);
      expect(result.wishesWithCalculatedPity[29].pity, 30);
      expect(result.wishesWithCalculatedPity[74].pity, 45);
      expect(result.wishesWithCalculatedPity[74].previousFiveStarName, 'Mona');
    });

    test('4★ pity resets at 4★ pull without resetting 5★ pity', () {
      final List<Wish> wishes = [];
      for (int i = 1; i <= 15; i++) {
        final isFourStar = (i == 10);
        wishes.add(
          Wish(
            id: 'w_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1).add(Duration(minutes: i)),
            itemName: isFourStar ? 'Bennett' : 'Debate Club',
            itemType: isFourStar ? WishItemType.character : WishItemType.weapon,
            rarity: isFourStar ? 4 : 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
        );
      }

      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      expect(result.currentPity, 15);
      expect(result.fourStarPity, 5); // 15 - 10 = 5 pulls since last 4★
      expect(result.wishesWithCalculatedPity[9].pity, 10);
    });

    test('5★ pull does NOT reset 4★ pity counter in Genshin Impact rules', () {
      // 5 3★ pulls, 1 5★ pull, 2 3★ pulls
      final wishes = [
        for (int i = 1; i <= 5; i++)
          Wish(
            id: 'w3_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 10, i),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
        Wish(
          id: 'w5_1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1, 10, 6),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 0,
          createdAt: DateTime(2026, 1, 1),
        ),
        for (int i = 7; i <= 8; i++)
          Wish(
            id: 'w3_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 10, i),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
      ];

      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      // 5★ pity was reset to 0 at wish 6, then 2 wishes made -> current 5★ pity = 2
      expect(result.currentPity, 2);
      // 4★ pity was NOT reset by the 5★ pull! Total wishes without 4★ = 8
      expect(result.fourStarPity, 8);
    });

    test('Concurrent Character Banners (301 and 400) share pity', () {
      final wishes = [
        // 20 pulls on Banner 301
        for (int i = 1; i <= 20; i++)
          Wish(
            id: 'w301_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 10, i),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
        // 15 pulls on Banner 400 (Character Event-2)
        for (int i = 21; i <= 35; i++)
          Wish(
            id: 'w400_$i',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 10, i),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '400',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1),
          ),
      ];

      // Querying for characterEvent should include both 301 and 400
      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      expect(result.currentPity, 35);
      expect(result.wishesWithCalculatedPity.length, 35);
    });

    test(
      'Incomplete banner metadata does not sever an authentic guarantee chain',
      () {
        Wish fiveStar(String id, String name, DateTime time, String gachaType) {
          return Wish(
            id: id,
            accountId: 'real-chain',
            externalWishId: 'hoyo-$id',
            time: time,
            itemName: name,
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: gachaType,
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: time,
          );
        }

        final wishes = [
          fiveStar('1', 'Mona', DateTime.utc(2026, 2, 17), '301'),
          fiveStar('2', 'Flins', DateTime.utc(2026, 2, 28), '400'),
          fiveStar('3', 'Flins', DateTime.utc(2026, 3, 10), '400'),
          fiveStar('4', 'Escoffier', DateTime.utc(2026, 3, 20), '400'),
          fiveStar('5', 'Skirk', DateTime.utc(2026, 3, 27), '301'),
        ];

        final result = calculator.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );
        final resolved = result.wishesWithCalculatedPity;

        expect(resolved.map((wish) => wish.acquisitionContext), [
          AcquisitionContext.offBannerLoss,
          AcquisitionContext.guaranteed,
          AcquisitionContext.nonGuaranteedFeatured,
          AcquisitionContext.nonGuaranteedFeatured,
          AcquisitionContext.nonGuaranteedFeatured,
        ]);
        expect(result.currentGuarantee, GuaranteeState.notGuaranteed);
        expect(
          resolved.where(
            (wish) => wish.acquisitionContext == AcquisitionContext.unknown,
          ),
          isEmpty,
        );
      },
    );

    test('A future trusted character record is not blocked by catalog lag', () {
      final time = DateTime.utc(2030, 1, 1);
      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: [
          Wish(
            id: 'future',
            accountId: 'acc1',
            externalWishId: 'official-future-record',
            time: time,
            itemName: 'Future Character',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: time,
          ),
        ],
        bannerType: BannerType.characterEvent,
      );

      expect(
        result.wishesWithCalculatedPity.single.featuredStatus,
        FeaturedStatus.featured,
      );
      expect(result.currentGuarantee, GuaranteeState.notGuaranteed);
    });

    test('An unrecognized manual character remains unknown', () {
      final time = DateTime.utc(2030, 1, 1);
      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: [
          Wish(
            id: 'manual-future',
            accountId: 'acc1',
            time: time,
            itemName: 'Invented Character',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.manual,
            pity: 0,
            createdAt: time,
          ),
        ],
        bannerType: BannerType.characterEvent,
      );

      expect(
        result.wishesWithCalculatedPity.single.featuredStatus,
        FeaturedStatus.unknown,
      );
      expect(result.currentGuarantee, GuaranteeState.unknown);
    });

    test('Two loss cycles flag the next 50/50 win for Radiance review', () {
      Wish fiveStar(
        String id,
        String name,
        DateTime time, {
        RadianceResolution radiance = RadianceResolution.notApplicable,
      }) {
        return Wish(
          id: id,
          accountId: 'radiance-chain',
          externalWishId: 'hoyo-$id',
          time: time,
          itemName: name,
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 0,
          radianceResolution: radiance,
          createdAt: time,
        );
      }

      final baseWishes = [
        fiveStar('1', 'Mona', DateTime.utc(2026, 1, 1)),
        fiveStar('2', 'Varesa', DateTime.utc(2026, 1, 2)),
        fiveStar('3', 'Jean', DateTime.utc(2026, 2, 1)),
        fiveStar('4', 'Colombina', DateTime.utc(2026, 2, 2)),
      ];
      final candidate = fiveStar('5', 'Odette', DateTime.utc(2026, 8, 25));

      PityCalculationResult calculate(Wish last) {
        return calculator.calculatePityChain(
          wishesChronologicalAscending: [...baseWishes, last],
          bannerType: BannerType.characterEvent,
        );
      }

      final suggested = calculate(candidate).wishesWithCalculatedPity.last;
      expect(suggested.radianceResolution, RadianceResolution.possible);
      expect(suggested.radianceReviewSuggested, isTrue);
      expect(
        calculate(
          candidate.copyWith(radianceResolution: RadianceResolution.confirmed),
        ).wishesWithCalculatedPity.last.radianceResolution,
        RadianceResolution.confirmed,
      );
      expect(
        calculate(
          candidate.copyWith(
            radianceResolution: RadianceResolution.notTriggered,
          ),
        ).wishesWithCalculatedPity.last.radianceResolution,
        RadianceResolution.notTriggered,
      );
    });

    test('One loss cycle does not show a Radiance confirmation candidate', () {
      Wish fiveStar(String id, String name, DateTime time) => Wish(
        id: id,
        accountId: 'one-loss',
        externalWishId: 'hoyo-$id',
        time: time,
        itemName: name,
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 0,
        createdAt: time,
      );

      final result = calculator.calculatePityChain(
        wishesChronologicalAscending: [
          fiveStar('loss', 'Mona', DateTime.utc(2026, 1, 1)),
          fiveStar('guaranteed', 'Varesa', DateTime.utc(2026, 1, 2)),
          fiveStar('win', 'Neuvillette', DateTime.utc(2026, 2, 1)),
        ],
        bannerType: BannerType.characterEvent,
      );

      expect(
        result.wishesWithCalculatedPity.last.radianceResolution,
        RadianceResolution.possible,
      );
      expect(
        result.wishesWithCalculatedPity.last.radianceReviewSuggested,
        isFalse,
      );
    });

    test(
      'Banner isolation: weapon banner wishes do not bleed into character pity',
      () {
        final wishes = [
          // 10 pulls on Weapon Banner (302)
          for (int i = 1; i <= 10; i++)
            Wish(
              id: 'w302_$i',
              accountId: 'acc1',
              time: DateTime(2026, 1, 1, 10, i),
              itemName: 'The Flute',
              itemType: WishItemType.weapon,
              rarity: 4,
              gachaType: '302',
              bannerType: BannerType.weaponEvent,
              source: WishSource.automatic,
              pity: 0,
              createdAt: DateTime(2026, 1, 1),
            ),
          // 5 pulls on Character Banner (301)
          for (int i = 11; i <= 15; i++)
            Wish(
              id: 'w301_$i',
              accountId: 'acc1',
              time: DateTime(2026, 1, 1, 10, i),
              itemName: 'Debate Club',
              itemType: WishItemType.weapon,
              rarity: 3,
              gachaType: '301',
              bannerType: BannerType.characterEvent,
              source: WishSource.automatic,
              pity: 0,
              createdAt: DateTime(2026, 1, 1),
            ),
        ];

        final charResult = calculator.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );
        expect(charResult.currentPity, 5);

        final weaponResult = calculator.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.weaponEvent,
        );
        expect(weaponResult.currentPity, 10);
      },
    );

    test(
      'Star Rail collaboration and event Warp pity never bleed together',
      () {
        Wish pull({
          required String id,
          required BannerType banner,
          required String gachaType,
          int rarity = 3,
          AcquisitionContext acquisition = AcquisitionContext.unknown,
        }) => Wish(
          gameId: GameId.honkaiStarRail,
          id: id,
          accountId: 'hsr-account',
          time: DateTime.utc(2026, 1, 1).add(Duration(minutes: int.parse(id))),
          itemName: rarity == 5 ? 'Five star' : 'Light Cone',
          itemType: rarity == 5 ? WishItemType.character : WishItemType.weapon,
          rarity: rarity,
          gachaType: gachaType,
          bannerType: banner,
          source: WishSource.automatic,
          pity: 0,
          acquisitionContext: acquisition,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        final wishes = [
          pull(id: '1', banner: BannerType.hsrCharacterEvent, gachaType: '11'),
          pull(
            id: '2',
            banner: BannerType.hsrCollaborationCharacter,
            gachaType: '21',
          ),
          pull(
            id: '3',
            banner: BannerType.hsrCharacterEvent,
            gachaType: '11',
            rarity: 5,
            acquisition: AcquisitionContext.offBannerLoss,
          ),
        ];

        final event = calculator.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.hsrCharacterEvent,
        );
        final collaboration = calculator.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.hsrCollaborationCharacter,
        );

        expect(event.wishesWithCalculatedPity.last.pity, 2);
        expect(event.currentGuarantee, GuaranteeState.guaranteed);
        expect(collaboration.currentPity, 1);
        expect(collaboration.wishesWithCalculatedPity, hasLength(1));
      },
    );
  });
}
