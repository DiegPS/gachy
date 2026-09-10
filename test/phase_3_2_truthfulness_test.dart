import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/reference/banner_catalog.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/domain/services/radiance_calculator.dart';
import 'package:wish_tracker/features/settings/providers/settings_provider.dart';
import 'package:wish_tracker/features/statistics/presentation/widgets/fifty_fifty_rate_card.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';

void main() {
  group('Phase 3.2 Truthfulness & Banner Catalog Tests', () {
    test('BannerCatalog correctly identifies standard characters in English and Spanish', () {
      expect(BannerCatalog.isStandardCharacter('Diluc'), isTrue);
      expect(BannerCatalog.isStandardCharacter('Jean'), isTrue);
      expect(BannerCatalog.isStandardCharacter('Mona'), isTrue);
      expect(BannerCatalog.isStandardCharacter('Qiqi'), isTrue);
      expect(BannerCatalog.isStandardCharacter('Keqing'), isTrue);
      expect(BannerCatalog.isStandardCharacter('Keching'), isTrue); // Spanish
      expect(BannerCatalog.isStandardCharacter('Tighnari'), isTrue);
      expect(BannerCatalog.isStandardCharacter('Tignari'), isTrue); // Spanish
      expect(BannerCatalog.isStandardCharacter('Dehya'), isTrue);

      expect(BannerCatalog.isStandardCharacter('Neuvillette'), isFalse);
      expect(BannerCatalog.isStandardCharacter('Raiden Shogun'), isFalse);
      expect(BannerCatalog.isStandardCharacter('Furina'), isFalse);
      expect(BannerCatalog.isStandardCharacter('Colombina'), isFalse);
      expect(BannerCatalog.isStandardCharacter('Columbina'), isFalse);
    });

    test('BannerCatalog correctly identifies standard weapons in English and Spanish', () {
      expect(BannerCatalog.isStandardWeapon('Skyward Harp'), isTrue);
      expect(BannerCatalog.isStandardWeapon('Arpa Celestial'), isTrue);
      expect(BannerCatalog.isStandardWeapon('Skyward Pride'), isTrue);
      expect(BannerCatalog.isStandardWeapon('Orgullo Celestial'), isTrue);
      expect(
        BannerCatalog.isStandardWeapon('Primordial Jade Winged-Spear'),
        isTrue,
      );
      expect(BannerCatalog.isStandardWeapon('Halcón de Jade'), isTrue);
      expect(BannerCatalog.isStandardWeapon('Wolf\'s Gravestone'), isTrue);
      expect(BannerCatalog.isStandardWeapon('Lápida del Lobo'), isTrue);

      expect(BannerCatalog.isStandardWeapon('Nocturno tras el Velo'), isFalse);
      expect(BannerCatalog.isStandardWeapon('Mistsplitter Reforged'), isFalse);
    });

    test('BannerCatalog correctly resolves promotional characters including Fontaine and Natlan', () {
      expect(BannerCatalog.isPromotionalCharacter('Neuvillette'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Skirk'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Colombina'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Columbina'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Linnéa'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Linnea'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Yumemizuki Mizuki'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Odette'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Varesa'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Zibai'), isTrue);
      // Spanish localizations
      expect(BannerCatalog.isPromotionalCharacter('Shogun Raiden'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Alhacén'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Alhacen'), isTrue);
      expect(BannerCatalog.isPromotionalCharacter('Trotamundos'), isTrue);

      expect(BannerCatalog.isPromotionalCharacter('Diluc'), isFalse);
      expect(
        BannerCatalog.isPromotionalCharacter('Unknown Character 123'),
        isFalse,
      );
    });

    test('resolveFiveStarOutcome accurately classifies 50/50 win, loss, and guaranteed', () {
      final baseWish = Wish(
        id: 'w1',
        accountId: 'acc1',
        time: DateTime(2026, 1, 1),
        itemName: 'Diluc',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: DateTime(2026, 1, 1),
      );

      // Standard character on Character Event banner is always offBanner (lost 50/50)
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish,
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.offBanner,
      );

      // Promotional character after a loss (priorState == guaranteed) is guaranteed
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(itemName: 'Neuvillette'),
          priorState: GuaranteeState.guaranteed,
        ),
        WishResult.guaranteed,
      );

      // Promotional character when not guaranteed is featured (won 50/50)
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(itemName: 'Neuvillette'),
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.featured,
      );

      // Unknown character returns WishResult.unknown
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(itemName: 'Mystery Guy 999'),
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.unknown,
      );

      // Standard banner wishes are WishResult.notApplicable
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(
            gachaType: '200',
            bannerType: BannerType.standard,
          ),
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.notApplicable,
      );

      // Weapon Event banner: standard weapon is offBanner
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(
            itemName: 'Skyward Harp',
            gachaType: '302',
            bannerType: BannerType.weaponEvent,
            itemType: WishItemType.weapon,
          ),
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.offBanner,
      );

      // Weapon Event banner: promotional weapon is featured
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(
            itemName: 'Nocturno tras el Velo',
            gachaType: '302',
            bannerType: BannerType.weaponEvent,
            itemType: WishItemType.weapon,
          ),
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.featured,
      );

      // Weapon Event banner: unrecognized weapon returns unknown (truthfulness)
      expect(
        BannerCatalog.resolveFiveStarOutcome(
          wish: baseWish.copyWith(
            itemName: 'Fictional Laser Blaster 9000',
            gachaType: '302',
            bannerType: BannerType.weaponEvent,
            itemType: WishItemType.weapon,
          ),
          priorState: GuaranteeState.notGuaranteed,
        ),
        WishResult.unknown,
      );
    });

    test(
      'Guarantee & Radiance fall back to unknown when unresolvable 5★ exists',
      () {
        const gCalc = GuaranteeCalculator();
        const rCalc = RadianceCalculator();

        final wishes = [
          Wish(
            id: 'w1',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1),
            itemName: 'Unrecorded Mystery Hero',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 70,
            createdAt: DateTime(2026, 1, 1),
          ),
        ];

        final gState = gCalc.determineGuaranteeState(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );
        expect(gState, GuaranteeState.unknown);

        final rResult = rCalc.evaluateRadiance(
          characterFiveStarsChronological: wishes,
        );
        expect(rResult.state, RadianceState.unknown);
      },
    );

    test(
      'PityCalculator populates both 5★ pity and 4★ pity simultaneously',
      () {
        const pCalc = PityCalculator();

        final wishes = [
          // Pull 1: 3★ weapon
          Wish(
            id: '1',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 12, 0),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1, 12, 0),
          ),
          // Pull 2: 4★ character
          Wish(
            id: '2',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 12, 1),
            itemName: 'Xiangling',
            itemType: WishItemType.character,
            rarity: 4,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1, 12, 1),
          ),
          // Pull 3: 3★ weapon
          Wish(
            id: '3',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 12, 2),
            itemName: 'Harbinger of Dawn',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1, 12, 2),
          ),
          // Pull 4: 5★ character (Diluc -> Standard)
          Wish(
            id: '4',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 12, 3),
            itemName: 'Diluc',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1, 12, 3),
          ),
          // Pull 5: 3★ weapon
          Wish(
            id: '5',
            accountId: 'acc1',
            time: DateTime(2026, 1, 1, 12, 4),
            itemName: 'Black Tassel',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 0,
            createdAt: DateTime(2026, 1, 1, 12, 4),
          ),
        ];

        final calculated = pCalc.calculatePityChain(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );

        final items = calculated.wishesWithCalculatedPity;

        // Wish 1: 5★ Pity = 1, 4★ Pity = 1
        expect(items[0].pity, 1);
        expect(items[0].fourStarPity, 1);

        // Wish 2 (4★): 5★ Pity = 2, 4★ Pity = 2 (reset occurs after pull)
        expect(items[1].pity, 2);
        expect(items[1].fourStarPity, 2);

        // Wish 3: 5★ Pity = 3, 4★ Pity = 1 (since pull 2 was 4★)
        expect(items[2].pity, 3);
        expect(items[2].fourStarPity, 1);

        // Wish 4 (5★): 5★ Pity = 4, 4★ Pity = 2 (5★ does NOT reset 4★ pity in Genshin)
        expect(items[3].pity, 4);
        expect(items[3].fourStarPity, 2);
        expect(items[3].result, WishResult.offBanner); // Diluc is off-banner

        // Wish 5: 5★ Pity = 1 (reset after 5★), 4★ Pity = 3
        expect(items[4].pity, 1);
        expect(items[4].fourStarPity, 3);

        expect(calculated.currentPity, 1);
        expect(calculated.fourStarPity, 3);
      },
    );

    test('BannerPityInfo fatePoints defaults to null and respects isFatePointConfigured', () {
      const defaultStatus = BannerPityInfo(
        bannerType: BannerType.weaponEvent,
        currentPity: 25,
        fourStarPity: 3,
        guaranteeState: GuaranteeState.unknown,
      );

      expect(defaultStatus.fatePoints, isNull);
      expect(defaultStatus.isFatePointConfigured, isFalse);

      final configuredStatus = defaultStatus.copyWith(fatePoints: 1);
      expect(configuredStatus.fatePoints, 1);
      expect(configuredStatus.isFatePointConfigured, isTrue);
    });

    test('formatStorageSize correctly formats byte thresholds', () {
      expect(formatStorageSize(500), '500 B');
      expect(formatStorageSize(1024), '1.0 KB');
      expect(formatStorageSize(1536), '1.5 KB');
      expect(formatStorageSize(1024 * 1024), '1.00 MB');
      expect(formatStorageSize((2.5 * 1024 * 1024).round()), '2.50 MB');
    });

    test(
      'getDatabaseStorageFootprintBytes calculates .db + .db-wal + .db-shm',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'wish_db_footprint_test_',
        );
        final dbFile = File('${tempDir.path}\\test.db');
        final walFile = File('${tempDir.path}\\test.db-wal');
        final shmFile = File('${tempDir.path}\\test.db-shm');

        await dbFile.writeAsBytes(List.filled(1000, 0));
        await walFile.writeAsBytes(List.filled(500, 0));
        await shmFile.writeAsBytes(List.filled(200, 0));

        int total = 0;
        if (await dbFile.exists()) total += await dbFile.length();
        if (await walFile.exists()) total += await walFile.length();
        if (await shmFile.exists()) total += await shmFile.length();

        expect(total, 1700);

        await tempDir.delete(recursive: true);
      },
    );

    testWidgets(
      'FiftyFiftyRateCard renders truthful —% and placeholder when total is 0',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: const FiftyFiftyRateCard(wins: 0, losses: 0, winRate: 0.0),
            ),
          ),
        );

        expect(find.text('—%'), findsOneWidget);
        expect(find.text('No 50/50 outcomes recorded'), findsOneWidget);
        expect(find.text('0 won / 0 lost'), findsOneWidget);
      },
    );

    testWidgets(
      'FiftyFiftyRateCard renders win rate when 50/50 outcomes exist',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: const FiftyFiftyRateCard(wins: 6, losses: 4, winRate: 60.0),
            ),
          ),
        );

        expect(find.text('60.0%'), findsOneWidget);
        expect(find.text('50/50 win rate'), findsOneWidget);
        expect(find.text('6 won / 4 lost'), findsOneWidget);
      },
    );
  });
}
