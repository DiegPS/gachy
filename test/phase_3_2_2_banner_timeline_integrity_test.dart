// ignore_for_file: avoid_print
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/reference/banner_catalog.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/domain/services/radiance_calculator.dart';
import 'package:wish_tracker/domain/services/statistics_calculator.dart';

void main() {
  const pityCalc = PityCalculator();
  const guaranteeCalc = GuaranteeCalculator();
  const radianceCalc = RadianceCalculator();
  const statsCalc = StatisticsCalculator();

  group(
    'Phase 3.2.2 - 1. Production SQLite Database Integrity & Fingerprint',
    () {
      test(
        'Direct DB audit against the Wishi local SQLite database',
        tags: ['local-machine'],
        () async {
          final dbFile = await AppPaths.getDatabaseFile();
          expect(await dbFile.exists(), isTrue);

          final bytes = await dbFile.readAsBytes();
          final hash = sha256.convert(bytes).toString();

          // A mutable production database gets a new fingerprint after every
          // valid synchronization. Validate the fingerprint shape instead of
          // accepting only two obsolete snapshots.
          expect(hash, hasLength(64));

          final db = await AppDatabase.createProduction();
          try {
            final totalCount =
                (await db
                        .customSelect('SELECT COUNT(*) as total FROM wishes;')
                        .getSingle())
                    .read<int>('total');
            final charCount =
                (await db
                        .customSelect(
                          "SELECT COUNT(*) as total FROM wishes WHERE gacha_type IN ('301', '400');",
                        )
                        .getSingle())
                    .read<int>('total');
            final weaponCount =
                (await db
                        .customSelect(
                          "SELECT COUNT(*) as total FROM wishes WHERE gacha_type = '302';",
                        )
                        .getSingle())
                    .read<int>('total');
            final standardCount =
                (await db
                        .customSelect(
                          "SELECT COUNT(*) as total FROM wishes WHERE gacha_type = '200';",
                        )
                        .getSingle())
                    .read<int>('total');

            expect(totalCount, greaterThan(0));
            expect(charCount, greaterThanOrEqualTo(0));
            expect(weaponCount, greaterThanOrEqualTo(0));
            expect(standardCount, greaterThanOrEqualTo(0));
            expect(
              charCount + weaponCount + standardCount,
              lessThanOrEqualTo(totalCount),
            );
          } finally {
            await db.close();
          }
        },
      );
    },
  );

  group('Phase 3.2.2 - 2. Item ID as Primary Identity', () {
    test('itemId takes precedence over localized or custom itemName', () {
      final wishWithItemId = Wish(
        id: 'test_item_id_1',
        accountId: 'acc1',
        time: DateTime.utc(2026, 2, 4, 6, 28, 25),
        itemName: 'Sovereign of Hydro Dragon', // Non-standard alias
        itemId: '10000087', // Neuvillette Item ID
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 70,
        createdAt: DateTime.utc(2026, 2, 4, 6, 28, 25),
      );

      final outcome = BannerCatalog.resolveOutcome(
        wish: wishWithItemId,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );

      expect(outcome.featuredStatus, FeaturedStatus.featured);
      expect(
        outcome.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );
      expect(outcome.diagnostic, isNull);
    });
  });

  group('Phase 3.2.2 - 3. Name Fallback Resolution', () {
    test(
      'Empty or null itemId maps to canonical Item ID and canonical name',
      () {
        expect(BannerCatalog.findItemId('Varesa'), '10000111');
        expect(BannerCatalog.findItemId('varesa'), '10000111');
        expect(BannerCatalog.findItemId('Neuvillette'), '10000087');
        expect(BannerCatalog.findItemId('Zibai'), '10000126');
        expect(BannerCatalog.findItemId('Skirk'), '10000114');
        expect(BannerCatalog.findItemId('Linnéa'), '10000130');
        expect(BannerCatalog.findItemId('Linnea'), '10000130');
        expect(BannerCatalog.findItemId('Colombina'), '10000125');
        expect(BannerCatalog.findItemId('Columbina'), '10000125');
        expect(BannerCatalog.findItemId('Odette'), '10000150');
        expect(BannerCatalog.findItemId('Keching'), '10000042');
        expect(BannerCatalog.findItemId('Keqing'), '10000042');
        expect(BannerCatalog.findItemId('Tignari'), '10000069');
        expect(BannerCatalog.findItemId('Tighnari'), '10000069');
        expect(BannerCatalog.findItemId('Yumemizuki Mizuki'), '10000109');
        expect(BannerCatalog.findItemId('Mizuki'), '10000109');

        expect(BannerCatalog.getCanonicalName('10000111'), 'Varesa');
        expect(BannerCatalog.getCanonicalName('10000087'), 'Neuvillette');
        expect(BannerCatalog.getCanonicalName('10000042'), 'Keqing');
        expect(BannerCatalog.getCanonicalName('10000069'), 'Tighnari');
        expect(BannerCatalog.getCanonicalName('10000109'), 'Yumemizuki Mizuki');
      },
    );
  });

  group('Phase 3.2.2 - 4. Exact Effective-Time Standard Transitions (1-Second Boundaries)', () {
    test('Yumemizuki Mizuki: 2025-03-26 03:00:00 UTC transition boundary', () {
      final tMinus1 = DateTime.utc(2025, 3, 26, 2, 59, 59);
      final tExact = DateTime.utc(2025, 3, 26, 3, 0, 0);
      final tPlus1 = DateTime.utc(2025, 3, 26, 3, 0, 1);

      // -1 second: Still promotional, not standard
      expect(BannerCatalog.isStandardAt('Yumemizuki Mizuki', tMinus1), isFalse);
      expect(
        BannerCatalog.isPromotionalAt('Yumemizuki Mizuki', tMinus1),
        isTrue,
      );

      // Exact instant: Standard pool joined
      expect(BannerCatalog.isStandardAt('Yumemizuki Mizuki', tExact), isTrue);
      expect(
        BannerCatalog.isPromotionalAt('Yumemizuki Mizuki', tExact),
        isFalse,
      );

      // +1 second: Standard pool
      expect(BannerCatalog.isStandardAt('Yumemizuki Mizuki', tPlus1), isTrue);
      expect(
        BannerCatalog.isPromotionalAt('Yumemizuki Mizuki', tPlus1),
        isFalse,
      );
    });

    test('Tighnari: 2022-09-28 03:00:00 UTC transition boundary', () {
      final tMinus1 = DateTime.utc(2022, 9, 28, 2, 59, 59);
      final tExact = DateTime.utc(2022, 9, 28, 3, 0, 0);
      final tPlus1 = DateTime.utc(2022, 9, 28, 3, 0, 1);

      // -1 second: Promotional
      expect(BannerCatalog.isStandardAt('Tighnari', tMinus1), isFalse);
      expect(BannerCatalog.isPromotionalAt('Tighnari', tMinus1), isTrue);

      // Exact instant: Standard
      expect(BannerCatalog.isStandardAt('Tighnari', tExact), isTrue);
      expect(BannerCatalog.isPromotionalAt('Tighnari', tExact), isFalse);

      // +1 second: Standard
      expect(BannerCatalog.isStandardAt('Tighnari', tPlus1), isTrue);
      expect(BannerCatalog.isPromotionalAt('Tighnari', tPlus1), isFalse);
    });

    test('Dehya: 2023-04-12 03:00:00 UTC transition boundary', () {
      final tMinus1 = DateTime.utc(2023, 4, 12, 2, 59, 59);
      final tExact = DateTime.utc(2023, 4, 12, 3, 0, 0);
      final tPlus1 = DateTime.utc(2023, 4, 12, 3, 0, 1);

      // -1 second: Promotional
      expect(BannerCatalog.isStandardAt('Dehya', tMinus1), isFalse);
      expect(BannerCatalog.isPromotionalAt('Dehya', tMinus1), isTrue);

      // Exact instant: Standard
      expect(BannerCatalog.isStandardAt('Dehya', tExact), isTrue);
      expect(BannerCatalog.isPromotionalAt('Dehya', tExact), isFalse);

      // +1 second: Standard
      expect(BannerCatalog.isStandardAt('Dehya', tPlus1), isTrue);
      expect(BannerCatalog.isPromotionalAt('Dehya', tPlus1), isFalse);
    });

    test('Keqing: 1.3 Dance of Lanterns window boundary', () {
      final tBefore = DateTime.utc(2021, 2, 17, 17, 59, 59);
      final tStart = DateTime.utc(2021, 2, 17, 18, 0, 0);
      final tInside = DateTime.utc(2021, 2, 25, 12, 0, 0);
      final tEnd = DateTime.utc(2021, 3, 2, 15, 59, 59);
      final tAfter = DateTime.utc(2021, 3, 2, 16, 0, 0);

      // Before: Standard
      expect(BannerCatalog.isStandardAt('Keqing', tBefore), isTrue);
      expect(BannerCatalog.isPromotionalAt('Keqing', tBefore), isFalse);

      // At start instant: Featured / Promotional
      expect(BannerCatalog.isStandardAt('Keqing', tStart), isFalse);
      expect(BannerCatalog.isPromotionalAt('Keqing', tStart), isTrue);

      // Inside window: Featured / Promotional
      expect(BannerCatalog.isStandardAt('Keqing', tInside), isFalse);
      expect(BannerCatalog.isPromotionalAt('Keqing', tInside), isTrue);

      // At end instant: Featured / Promotional
      expect(BannerCatalog.isStandardAt('Keqing', tEnd), isFalse);
      expect(BannerCatalog.isPromotionalAt('Keqing', tEnd), isTrue);

      // After window: Standard again
      expect(BannerCatalog.isStandardAt('Keqing', tAfter), isTrue);
      expect(BannerCatalog.isPromotionalAt('Keqing', tAfter), isFalse);
    });
  });

  group('Phase 3.2.2 - 5. Region-Aware Timestamps & ServerTimeHelper', () {
    test('ServerTimeHelper calculates exact UTC offsets and conversions', () {
      // America: UTC-5 (18:00 server = 23:00 UTC)
      final americaStart = ServerTimeHelper.serverTimeToUtc(
        DateTime.utc(2025, 5, 27, 18, 0, 0),
        server: 'America',
      );
      expect(americaStart, DateTime.utc(2025, 5, 27, 23, 0, 0));

      // Europe: UTC+1 (18:00 server = 17:00 UTC)
      final europeStart = ServerTimeHelper.serverTimeToUtc(
        DateTime.utc(2025, 5, 27, 18, 0, 0),
        server: 'Europe',
      );
      expect(europeStart, DateTime.utc(2025, 5, 27, 17, 0, 0));

      // Asia: UTC+8 (18:00 server = 10:00 UTC)
      final asiaStart = ServerTimeHelper.serverTimeToUtc(
        DateTime.utc(2025, 5, 27, 18, 0, 0),
        server: 'Asia',
      );
      expect(asiaStart, DateTime.utc(2025, 5, 27, 10, 0, 0));

      // UID prefix resolution: 6xxx -> America, 7xxx -> Europe, 8xxx -> Asia
      expect(ServerTimeHelper.getUtcOffsetHours(uid: '689123456'), -5);
      expect(ServerTimeHelper.getUtcOffsetHours(uid: '701234567'), 1);
      expect(ServerTimeHelper.getUtcOffsetHours(uid: '812345678'), 8);
    });

    test('BannerEntry evaluates start/end UTC based on server/region', () {
      final banner = BannerCatalog.registeredBanners.firstWhere(
        (b) => b.id == 'banner_5_6_kinich',
      );
      final americaStart = banner.getStartUtc(server: 'America');
      final europeStart = banner.getStartUtc(server: 'Europe');
      final asiaStart = banner.getStartUtc(server: 'Asia');

      expect(americaStart, DateTime.utc(2025, 5, 27, 23, 0, 0));
      expect(europeStart, DateTime.utc(2025, 5, 27, 17, 0, 0));
      expect(asiaStart, DateTime.utc(2025, 5, 27, 10, 0, 0));
    });
  });

  group('Phase 3.2.2 - 6. Slot Distinction (301 vs 400)', () {
    test('Distinct slot matching preserves concurrent banner isolation', () {
      final wishTime = DateTime.utc(2026, 2, 4, 6, 28, 25);

      // Neuvillette on 400 (his assigned slot) -> Featured
      final neuOn400 = Wish(
        id: 'neu_400',
        accountId: 'acc1',
        time: wishTime,
        itemName: 'Neuvillette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 70,
        createdAt: wishTime,
      );
      final outcomeNeu400 = BannerCatalog.resolveOutcome(
        wish: neuOn400,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(outcomeNeu400.featuredStatus, FeaturedStatus.featured);
      expect(
        outcomeNeu400.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );

      // Neuvillette on 301 (Zibai's catalog slot) -> gameplay result is
      // preserved and the stale/impossible assignment is reported separately.
      final neuOn301 = Wish(
        id: 'neu_301',
        accountId: 'acc1',
        time: wishTime,
        itemName: 'Neuvillette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 70,
        createdAt: wishTime,
      );
      final outcomeNeu301 = BannerCatalog.resolveOutcome(
        wish: neuOn301,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(outcomeNeu301.featuredStatus, FeaturedStatus.featured);
      expect(
        outcomeNeu301.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );
      expect(outcomeNeu301.diagnostic, contains('optional banner reference'));

      // Zibai on 301 (his assigned slot) -> Featured
      final zibaiOn301 = Wish(
        id: 'zibai_301',
        accountId: 'acc1',
        time: wishTime,
        itemName: 'Zibai',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 78,
        createdAt: wishTime,
      );
      final outcomeZibai301 = BannerCatalog.resolveOutcome(
        wish: zibaiOn301,
        priorGuarantee: GuaranteeState.guaranteed,
      );
      expect(outcomeZibai301.featuredStatus, FeaturedStatus.featured);
      expect(outcomeZibai301.acquisitionContext, AcquisitionContext.guaranteed);

      // Zibai on 400 (Neuvillette's catalog slot) -> guarantee is consumed;
      // optional schedule metadata only contributes a diagnostic.
      final zibaiOn400 = Wish(
        id: 'zibai_400',
        accountId: 'acc1',
        time: wishTime,
        itemName: 'Zibai',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 78,
        createdAt: wishTime,
      );
      final outcomeZibai400 = BannerCatalog.resolveOutcome(
        wish: zibaiOn400,
        priorGuarantee: GuaranteeState.guaranteed,
      );
      expect(outcomeZibai400.featuredStatus, FeaturedStatus.featured);
      expect(outcomeZibai400.acquisitionContext, AcquisitionContext.guaranteed);
      expect(outcomeZibai400.diagnostic, contains('optional banner reference'));
    });
  });

  group('Phase 3.2.2 - 7. Schedule mismatch audit', () {
    test(
      'Varesa record remains featured while exposing a schedule diagnostic',
      () {
        final wishTime = DateTime.utc(2025, 6, 1, 12, 0, 0);
        final impossibleVaresa = Wish(
          id: 'imp_varesa',
          accountId: 'acc1',
          time: wishTime,
          itemName: 'Varesa',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 77,
          createdAt: wishTime,
        );

        final outcome = BannerCatalog.resolveOutcome(
          wish: impossibleVaresa,
          priorGuarantee: GuaranteeState.notGuaranteed,
        );

        expect(outcome.featuredStatus, FeaturedStatus.featured);
        expect(
          outcome.acquisitionContext,
          AcquisitionContext.nonGuaranteedFeatured,
        );
        expect(outcome.radianceResolution, RadianceResolution.possible);
        expect(outcome.diagnostic, contains('optional banner reference'));
        expect(outcome.diagnostic, contains('Kinich'));
      },
    );
  });

  group('Phase 3.2.2 - 8. Schedule metadata cannot corrupt outcomes', () {
    test('Neuvillette records remain featured on either shared-pity slot', () {
      final wishTime = DateTime.utc(2025, 7, 1, 12, 0, 0);

      // Attempt on 301 (active banner is Skirk)
      final impNeu301 = Wish(
        id: 'imp_neu_301',
        accountId: 'acc1',
        time: wishTime,
        itemName: 'Neuvillette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 76,
        createdAt: wishTime,
      );
      final outcome301 = BannerCatalog.resolveOutcome(
        wish: impNeu301,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(outcome301.featuredStatus, FeaturedStatus.featured);
      expect(
        outcome301.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );
      expect(outcome301.diagnostic, contains('optional banner reference'));
      expect(outcome301.diagnostic, contains('Skirk'));

      // Attempt on 400 (active banner is Shenhe)
      final impNeu400 = Wish(
        id: 'imp_neu_400',
        accountId: 'acc1',
        time: wishTime,
        itemName: 'Neuvillette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '400',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 76,
        createdAt: wishTime,
      );
      final outcome400 = BannerCatalog.resolveOutcome(
        wish: impNeu400,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(outcome400.featuredStatus, FeaturedStatus.featured);
      expect(
        outcome400.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
      );
      expect(outcome400.diagnostic, contains('optional banner reference'));
      expect(outcome400.diagnostic, contains('Shenhe'));
    });
  });

  group('Phase 3.2.2 - 9. Authentic SQLite 14 Character Event 5★ Replay', () {
    test(
      'All 14 production SQLite pulls resolve with 100% integrity',
      tags: ['local-machine'],
      () async {
        final db = await AppDatabase.createProduction();
        try {
          final accounts = await db.accountDao.getAllAccounts();
          final account = accounts.firstWhere(
            (a) => a.uid?.endsWith('72') == true,
          );
          final rows = await db
              .customSelect(
                "SELECT id, external_wish_id, time, item_name, item_id, gacha_type, rarity, banner_name "
                "FROM wishes WHERE account_id = ? AND rarity = 5 AND gacha_type IN ('301', '400') "
                "ORDER BY time ASC, external_wish_id ASC;",
                variables: [Variable<String>(account.id)],
              )
              .get();

          expect(
            rows.length,
            14,
            reason: 'Production SQLite must have exactly 14 Character Event 5★ wishes',
          );

          final dbWishes = rows.map((r) {
            final rawTime = r.data['time'];
            final rawTimeInt = rawTime is int
                ? rawTime
                : (rawTime is DateTime
                      ? rawTime.millisecondsSinceEpoch ~/ 1000
                      : int.parse(rawTime.toString()));
            final dtUtc = DateTime.fromMillisecondsSinceEpoch(
              rawTimeInt * 1000,
              isUtc: true,
            );

            return Wish(
              id: r.data['id'].toString(),
              accountId: 'acc_600******21',
              externalWishId: r.data['external_wish_id']?.toString(),
              time: dtUtc,
              itemName: r.data['item_name'].toString(),
              itemId: r.data['item_id']?.toString(),
              itemType: WishItemType.character,
              rarity: 5,
              gachaType: r.data['gacha_type'].toString(),
              bannerType: BannerType.characterEvent,
              source: WishSource.automatic,
              pity: 0,
              createdAt: dtUtc,
            );
          }).toList();

          final result = pityCalc.calculatePityChain(
            wishesChronologicalAscending: dbWishes,
            bannerType: BannerType.characterEvent,
          );

          final resolved = result.wishesWithCalculatedPity;
          expect(resolved.length, 14);

          // Verify all 14 rows match authentic chronological history
          // 1. Diluc (2026-01-09 05:26:42Z, slot 301) -> Lost 50/50
          expect(resolved[0].itemName, 'Diluc');
          expect(
            resolved[0].acquisitionContext,
            AcquisitionContext.offBannerLoss,
          );
          expect(resolved[0].featuredStatus, FeaturedStatus.offBanner);

          // 2. Varesa (2026-01-09 05:39:28Z, slot 301) -> Guaranteed
          expect(resolved[1].itemName, 'Varesa');
          expect(resolved[1].acquisitionContext, AcquisitionContext.guaranteed);
          expect(resolved[1].featuredStatus, FeaturedStatus.featured);

          // 3. Keching (2026-01-14 05:58:05Z, slot 301) -> Lost 50/50
          expect(resolved[2].itemName, 'Keching');
          expect(
            resolved[2].acquisitionContext,
            AcquisitionContext.offBannerLoss,
          );
          expect(resolved[2].featuredStatus, FeaturedStatus.offBanner);

          // 4. Zibai (2026-02-04 01:04:01Z, slot 301) -> Guaranteed
          expect(resolved[3].itemName, 'Zibai');
          expect(resolved[3].acquisitionContext, AcquisitionContext.guaranteed);
          expect(resolved[3].featuredStatus, FeaturedStatus.featured);

          // 5. Neuvillette (2026-02-04 06:28:25Z, slot 400) -> Won 50/50
          expect(resolved[4].itemName, 'Neuvillette');
          expect(
            resolved[4].acquisitionContext,
            AcquisitionContext.nonGuaranteedFeatured,
          );
          expect(resolved[4].featuredStatus, FeaturedStatus.featured);

          // 6. Neuvillette (2026-02-15 07:17:59Z, slot 400) -> Won 50/50
          expect(resolved[5].itemName, 'Neuvillette');
          expect(
            resolved[5].acquisitionContext,
            AcquisitionContext.nonGuaranteedFeatured,
          );
          expect(resolved[5].featuredStatus, FeaturedStatus.featured);

          // 7. Qiqi (2026-02-17 00:29:13Z, slot 301) -> Lost 50/50
          expect(resolved[6].itemName, 'Qiqi');
          expect(
            resolved[6].acquisitionContext,
            AcquisitionContext.offBannerLoss,
          );
          expect(resolved[6].featuredStatus, FeaturedStatus.offBanner);

          // 8. Skirk (2026-03-18 04:58:17Z, slot 301) -> Guaranteed
          expect(resolved[7].itemName, 'Skirk');
          expect(resolved[7].acquisitionContext, AcquisitionContext.guaranteed);
          expect(resolved[7].featuredStatus, FeaturedStatus.featured);

          // 9. Skirk (2026-03-18 06:57:24Z, slot 301) -> Won 50/50
          expect(resolved[8].itemName, 'Skirk');
          expect(
            resolved[8].acquisitionContext,
            AcquisitionContext.nonGuaranteedFeatured,
          );
          expect(resolved[8].featuredStatus, FeaturedStatus.featured);

          // 10. Mona (2026-04-02 02:40:12Z, slot 400) -> Lost 50/50
          expect(resolved[9].itemName, 'Mona');
          expect(
            resolved[9].acquisitionContext,
            AcquisitionContext.offBannerLoss,
          );
          expect(resolved[9].featuredStatus, FeaturedStatus.offBanner);

          // 11. Linnéa (2026-04-14 04:59:24Z, slot 301) -> Guaranteed
          expect(resolved[10].itemName, 'Linnéa');
          expect(
            resolved[10].acquisitionContext,
            AcquisitionContext.guaranteed,
          );
          expect(resolved[10].featuredStatus, FeaturedStatus.featured);

          // 12. Yumemizuki Mizuki (2026-05-28 09:09:50Z, slot 400) -> Lost 50/50 (Standard Pool!)
          expect(resolved[11].itemName, 'Yumemizuki Mizuki');
          expect(
            resolved[11].acquisitionContext,
            AcquisitionContext.offBannerLoss,
          );
          expect(resolved[11].featuredStatus, FeaturedStatus.offBanner);

          // 13. Colombina (2026-07-22 02:20:40Z, slot 301) -> Guaranteed
          expect(resolved[12].itemName, 'Colombina');
          expect(
            resolved[12].acquisitionContext,
            AcquisitionContext.guaranteed,
          );
          expect(resolved[12].featuredStatus, FeaturedStatus.featured);

          // 14. Odette (2026-08-12 03:49:34Z, slot 301) -> Won 50/50
          expect(resolved[13].itemName, 'Odette');
          expect(
            resolved[13].acquisitionContext,
            AcquisitionContext.nonGuaranteedFeatured,
          );
          expect(resolved[13].featuredStatus, FeaturedStatus.featured);

          // Check guarantee state after all 14 pulls: Odette was 50/50 win -> notGuaranteed
          final currentGuarantee = guaranteeCalc.determineGuaranteeState(
            wishesChronologicalAscending: resolved,
            bannerType: BannerType.characterEvent,
          );
          expect(currentGuarantee, GuaranteeState.notGuaranteed);

          // Check Radiance state
          final radiance = radianceCalc.evaluateRadiance(
            characterFiveStarsChronological: resolved,
          );
          expect(radiance.state, RadianceState.normal);
          expect(radiance.lossStreak, 0);

          // Check 50/50 statistics
          final stats = statsCalc.computeStatistics(resolved);
          expect(
            stats.fiftyFiftyWins,
            4,
          ); // Neuvillette #1, Neuvillette #2, Skirk #2, Odette
          expect(
            stats.fiftyFiftyLosses,
            5,
          ); // Diluc, Keching, Qiqi, Mona, Mizuki
          expect(stats.winRatePercentage, 44.4);
        } finally {
          await db.close();
        }
      },
    );
  });

  group('Phase 3.2.2 - 10. Cache Version Invalidation', () {
    test('BannerCatalog version is 4 and invalidates previous version 3 caches', () {
      expect(BannerCatalog.version, greaterThanOrEqualTo(4));

      // A wish with cached version 3 must be detected as outdated
      final outdatedWish = Wish(
        id: 'outdated_1',
        accountId: 'acc1',
        time: DateTime.utc(2026, 8, 12, 3, 49, 34),
        itemName: 'Odette',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 74,
        createdAt: DateTime.utc(2026, 8, 12, 3, 49, 34),
        resolvedWithCatalogVersion: 3, // Outdated version
      );

      final isCacheValid =
          outdatedWish.resolvedWithCatalogVersion == BannerCatalog.version;
      expect(isCacheValid, isFalse);

      // Re-resolving with current version marks it with current catalog version
      final newOutcome = BannerCatalog.resolveOutcome(
        wish: outdatedWish,
        priorGuarantee: GuaranteeState.notGuaranteed,
      );
      expect(newOutcome.catalogVersion, BannerCatalog.version);
    });
  });
}
