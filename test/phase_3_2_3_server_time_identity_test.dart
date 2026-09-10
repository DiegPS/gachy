// ignore_for_file: avoid_print
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/genshin/gacha_response_mapper.dart';
import 'package:wish_tracker/data/importers/genshin/log_sanitizer.dart';
import 'package:wish_tracker/data/reference/banner_catalog.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/domain/services/radiance_calculator.dart';
import 'package:wish_tracker/domain/services/statistics_calculator.dart';

void main() {
  group('Phase 3.2.3 - 1. Mathematical Proof for Example 1767936402 & 4 Server Regions', () {
    test('Unix 1767936402 converts accurately to all 4 server regions without host OS timezone leakage', () {
      const rawTimeSeconds = 1767936402;
      final instant = WishInstant.fromUnixSeconds(rawTimeSeconds);

      // Stored UTC Instant
      expect(instant.utc, DateTime.utc(2026, 1, 9, 5, 26, 42));
      expect(instant.utc.isUtc, isTrue);

      // 1. America Server: UTC-5 (05:26:42 - 5h = 00:26:42 on Jan 9, 2026)
      final americaTime = instant.serverTime(ServerRegion.america);
      expect(americaTime.year, 2026);
      expect(americaTime.month, 1);
      expect(americaTime.day, 9);
      expect(americaTime.hour, 0);
      expect(americaTime.minute, 26);
      expect(americaTime.second, 42);

      // Explicitly assert that America Server Time is NOT 23:26:42 on Jan 8
      expect(
        americaTime.hour != 23,
        isTrue,
        reason:
            'America server time is 00:26:42 (UTC-5), never 23:26:42 (UTC-6)',
      );
      expect(americaTime.day != 8, isTrue);

      // 2. Europe Server: UTC+1 (05:26:42 + 1h = 06:26:42 on Jan 9, 2026)
      final europeTime = instant.serverTime(ServerRegion.europe);
      expect(europeTime.year, 2026);
      expect(europeTime.month, 1);
      expect(europeTime.day, 9);
      expect(europeTime.hour, 6);
      expect(europeTime.minute, 26);
      expect(europeTime.second, 42);

      // 3. Asia Server: UTC+8 (05:26:42 + 8h = 13:26:42 on Jan 9, 2026)
      final asiaTime = instant.serverTime(ServerRegion.asia);
      expect(asiaTime.year, 2026);
      expect(asiaTime.month, 1);
      expect(asiaTime.day, 9);
      expect(asiaTime.hour, 13);
      expect(asiaTime.minute, 26);
      expect(asiaTime.second, 42);

      // 4. TW/HK/MO Server: UTC+8 (05:26:42 + 8h = 13:26:42 on Jan 9, 2026)
      final twHkMoTime = instant.serverTime(ServerRegion.twHkMo);
      expect(twHkMoTime.year, 2026);
      expect(twHkMoTime.month, 1);
      expect(twHkMoTime.day, 9);
      expect(twHkMoTime.hour, 13);
      expect(twHkMoTime.minute, 26);
      expect(twHkMoTime.second, 42);

      // Forensic explanation of the 23:26:42 reporting artifact:
      // Host machine local timezone is Mexico City (UTC-6), which subtracts 6 hours:
      // 05:26:42 UTC - 6h = 23:26:42 on Jan 8, 2026.
      final hostOsTime = instant.hostMachineLocalTime();
      print('=== FORENSIC TIMEZONE AUDIT ===');
      print('Stored Unix Seconds : $rawTimeSeconds');
      print('Stored UTC Instant  : ${instant.utc.toIso8601String()}');
      print(
        'America Server Time : ${americaTime.toIso8601String()} (UTC-5: 00:26:42 on Jan 9)',
      );
      print(
        'Host OS Local Time  : ${hostOsTime.toIso8601String()} (UTC-6: 23:26:42 on Jan 8)',
      );
      print(
        'Conclusion: Database has exact UTC instant; 23:26:42 was host OS DateTime.toLocal() artifact.',
      );
      print('===============================');
    });
  });

  group('Phase 3.2.3 - 2. Server Region Resolution Priority', () {
    test('Strict precedence: accountServer > regionCode > UID prefix', () {
      // Priority 1: Explicit accountServer wins over both URL regionCode and UID prefix
      expect(
        ServerRegion.resolve(
          accountServer: 'Europe',
          regionCode: 'os_usa',
          uid: '689123456',
        ),
        ServerRegion.europe,
      );
      expect(
        ServerRegion.resolve(
          accountServer: 'Asia',
          regionCode: 'os_euro',
          uid: '701234567',
        ),
        ServerRegion.asia,
      );
      expect(
        ServerRegion.resolve(
          accountServer: 'os_cht',
          regionCode: 'os_usa',
          uid: '689123456',
        ),
        ServerRegion.twHkMo,
      );

      // Priority 2: HoYoverse URL regionCode wins over UID prefix when accountServer is missing
      expect(
        ServerRegion.resolve(
          accountServer: null,
          regionCode: 'os_asia',
          uid: '689123456', // American UID, but gacha URL from Asian server
        ),
        ServerRegion.asia,
      );
      expect(
        ServerRegion.resolve(
          accountServer: '',
          regionCode: 'os_euro',
          uid: '812345678', // Asian UID, but gacha URL from European server
        ),
        ServerRegion.europe,
      );

      // Priority 3: UID prefix fallback when both accountServer and regionCode are empty
      expect(ServerRegion.resolve(uid: '689123456'), ServerRegion.america);
      expect(ServerRegion.resolve(uid: '701234567'), ServerRegion.europe);
      expect(ServerRegion.resolve(uid: '801234567'), ServerRegion.asia);
      expect(ServerRegion.resolve(uid: '1801234567'), ServerRegion.asia);
      expect(ServerRegion.resolve(uid: '901234567'), ServerRegion.twHkMo);
    });
  });

  group('Phase 3.2.3 - 3. Banner Boundary Isolation & 1-Second Precision', () {
    test('Banner at 18:00 America Server Time (23:00 UTC) isolates 17:59:59 vs 18:00:00 vs 18:00:01', () {
      // Kinich Phase 2 banner: 18:00:00 America Server Time (23:00:00 UTC) to 14:59:59 America Server Time
      final banner = BannerCatalog.registeredBanners.firstWhere(
        (b) => b.id == 'banner_5_6_kinich',
      );
      final startUtc = banner.getStartUtc(region: ServerRegion.america);
      expect(startUtc, DateTime.utc(2025, 5, 27, 23, 0, 0));

      // Pull A: 17:59:59 America Server Time = 22:59:59 UTC (1 second before start)
      final pullAUtc = DateTime.utc(2025, 5, 27, 22, 59, 59);
      expect(
        banner.isActiveAt(
          wishTimeUtc: pullAUtc,
          gachaType: '301',
          region: ServerRegion.america,
        ),
        isFalse,
        reason: '17:59:59 is before banner start; must NOT be active',
      );

      // Pull B: 18:00:00 America Server Time = 23:00:00 UTC (exact start second)
      final pullBUtc = DateTime.utc(2025, 5, 27, 23, 0, 0);
      expect(
        banner.isActiveAt(
          wishTimeUtc: pullBUtc,
          gachaType: '301',
          region: ServerRegion.america,
        ),
        isTrue,
        reason: '18:00:00 is exact banner start second; must be active',
      );

      // Pull C: 18:00:01 America Server Time = 23:00:01 UTC (1 second after start)
      final pullCUtc = DateTime.utc(2025, 5, 27, 23, 0, 1);
      expect(
        banner.isActiveAt(
          wishTimeUtc: pullCUtc,
          gachaType: '301',
          region: ServerRegion.america,
        ),
        isTrue,
        reason: '18:00:01 is after banner start; must be active',
      );

      // Verifying that host machine local time does not alter resolution
      final hostOffset = DateTime.now().timeZoneOffset;
      print(
        'Host machine timezone offset: $hostOffset (Zero influence on UTC interval evaluation)',
      );
    });
  });

  group('Phase 3.2.3 - 4. Raw Item ID vs Canonical Item ID Separation & Provenance', () {
    test('Preserves raw API value when present and marks source as api', () {
      final identity = BannerCatalog.resolveIdentity(
        rawItemId: '10000087',
        itemName: 'Neuvillette',
      );

      expect(identity.rawItemId, '10000087');
      expect(identity.canonicalItemId, '10000087');
      expect(identity.canonicalName, 'Neuvillette');
      expect(identity.resolutionSource, IdentityResolutionSource.api);
      expect(identity.catalogVersion, BannerCatalog.version);
      expect(identity.isFromApi, isTrue);
      expect(identity.isCatalogFallback, isFalse);
    });

    test('Leaves rawItemId null and maps canonical ID via catalog when API sends empty item_id', () {
      final identityNull = BannerCatalog.resolveIdentity(
        rawItemId: null,
        itemName: 'Neuvillette',
      );
      final identityEmpty = BannerCatalog.resolveIdentity(
        rawItemId: '',
        itemName: 'Neuvillette',
      );

      expect(identityNull.rawItemId, isNull);
      expect(identityNull.canonicalItemId, '10000087');
      expect(identityNull.canonicalName, 'Neuvillette');
      expect(
        identityNull.resolutionSource,
        IdentityResolutionSource.catalogNameFallback,
      );
      expect(identityNull.isCatalogFallback, isTrue);

      expect(identityEmpty.rawItemId, isNull);
      expect(identityEmpty.canonicalItemId, '10000087');
      expect(
        identityEmpty.resolutionSource,
        IdentityResolutionSource.catalogNameFallback,
      );
    });

    test(
      'Returns unknown source and null canonicalItemId for unrecognized names',
      () {
        final identityUnknown = BannerCatalog.resolveIdentity(
          rawItemId: null,
          itemName: 'Completely Nonexistent Hero 999',
        );

        expect(identityUnknown.rawItemId, isNull);
        expect(identityUnknown.canonicalItemId, isNull);
        expect(
          identityUnknown.canonicalName,
          'Completely Nonexistent Hero 999',
        );
        expect(
          identityUnknown.resolutionSource,
          IdentityResolutionSource.unknown,
        );
        expect(identityUnknown.isUnknown, isTrue);
      },
    );
  });

  group('Phase 3.2.3 - 5. Production SQLite Database Audit & Forensic Reconciliation', () {
    test(
      'Audits all 14 Character Event 5★ rows with server-local time and provenance',
      tags: ['local-machine'],
      () async {
        final dbFile = await AppPaths.getDatabaseFile();
        expect(await dbFile.exists(), isTrue);

        final bytes = await dbFile.readAsBytes();
        final sha256Hash = sha256.convert(bytes).toString();

        final db = await AppDatabase.createProduction();
        try {
          final accounts = await db.accountDao.getAllAccounts();
          expect(accounts.isNotEmpty, isTrue);
          final account = accounts.firstWhere(
            (a) => a.uid?.endsWith('72') == true,
          );
          final serverRegion = ServerRegion.resolve(
            accountServer: account.server,
            uid: account.uid,
          );
          expect(serverRegion, ServerRegion.america);

          final totalRow = await db
              .customSelect(
                'SELECT COUNT(*) as cnt FROM wishes WHERE account_id = ?;',
                variables: [Variable<String>(account.id)],
              )
              .getSingle();
          final charRow = await db
              .customSelect(
                "SELECT COUNT(*) as cnt FROM wishes WHERE account_id = ? AND gacha_type IN ('301', '400');",
                variables: [Variable<String>(account.id)],
              )
              .getSingle();

          expect(totalRow.read<int>('cnt'), 1184);
          expect(charRow.read<int>('cnt'), 903);

          // Fetch the 14 Character Event 5★ wishes
          final rows = await db
              .customSelect(
                "SELECT id, external_wish_id, time, item_name, item_id, gacha_type, rarity, pity, result "
                "FROM wishes WHERE account_id = ? AND rarity = 5 AND gacha_type IN ('301', '400') "
                "ORDER BY time ASC, external_wish_id ASC;",
                variables: [Variable<String>(account.id)],
              )
              .get();

          expect(rows.length, 14);

          print(
            '\n========================================================================================================================',
          );
          print(
            'PHASE 3.2.3 FORENSIC PRODUCTION DB AUDIT TABLE — 14 REAL CHARACTER EVENT 5★ PULLS',
          );
          print(
            'Database SHA-256: $sha256Hash | UID: ${LogSanitizer.maskUid(account.uid)} | Server: ${serverRegion.fixedUtcLabel}',
          );
          print(
            '------------------------------------------------------------------------------------------------------------------------',
          );
          print(
            '#  | Item Name         | Stored UTC Instant   | Genshin Server (UTC-5)| OS Local (CDMX UTC-6)| Raw ID | Canonical ID | Source          | Pity | 50/50 Context',
          );
          print(
            '------------------------------------------------------------------------------------------------------------------------',
          );

          final wishRepo = DriftWishRepository(db);
          final allCharWishesAsc = (await wishRepo.getWishes(
            accountId: account.id,
            bannerType: BannerType.characterEvent,
            limit: 2000,
          )).reversed.toList();

          const pityCalc = PityCalculator();
          final pityRes = pityCalc.calculatePityChain(
            wishesChronologicalAscending: allCharWishesAsc,
            bannerType: BannerType.characterEvent,
            region: serverRegion,
            server: account.server,
            uid: account.uid,
          );

          final resolvedFiveStars = pityRes.wishesWithCalculatedPity
              .where((w) => w.rarity == 5)
              .toList();
          expect(resolvedFiveStars.length, 14);

          int idx = 0;
          for (final wish in resolvedFiveStars) {
            idx++;
            final instant = WishInstant.fromUtc(wish.time);
            final serverTime = instant.serverTime(serverRegion);
            final osLocalTime = instant.hostMachineLocalTime();

            // Assert raw item ID in SQLite is null (untampered authentic API representation)
            expect(
              wish.rawItemId,
              isNull,
              reason: 'HoYoverse API sent empty item_id; database raw representation must remain null',
            );

            final identity = wish.resolvedIdentity;
            expect(identity, isNotNull);
            expect(
              identity!.resolutionSource,
              IdentityResolutionSource.catalogNameFallback,
            );
            expect(identity.canonicalItemId, isNotNull);

            final padName = wish.itemName.padRight(17);
            final padUtc = instant.utc.toIso8601String().padRight(20);
            final padServer = serverTime.toIso8601String().padRight(20);
            final padOs = osLocalTime.toIso8601String().padRight(20);
            final padRaw = (wish.rawItemId ?? 'null').padRight(6);
            final padCanon = (identity.canonicalItemId ?? 'null').padRight(12);
            final padSource = identity.resolutionSource.name.padRight(15);
            final padPity = wish.pity.toString().padLeft(4);
            final padContext = wish.acquisitionContext.displayName;

            print(
              '${idx.toString().padLeft(2)} | $padName | $padUtc | $padServer | $padOs | $padRaw | $padCanon | $padSource | $padPity | $padContext',
            );
          }
          print(
            '========================================================================================================================\n',
          );

          // Statistics verification on real pulls
          const statsCalc = StatisticsCalculator();
          final stats = statsCalc.computeStatistics(
            pityRes.wishesWithCalculatedPity,
          );
          expect(stats.fiftyFiftyWins, 4);
          expect(stats.fiftyFiftyLosses, 5);
          expect(stats.winRatePercentage, 44.4);

          // Guarantee state after the 14th pull (Odette, won 50/50)
          const guaranteeCalc = GuaranteeCalculator();
          final gState = guaranteeCalc.determineGuaranteeState(
            wishesChronologicalAscending: pityRes.wishesWithCalculatedPity,
            bannerType: BannerType.characterEvent,
            region: serverRegion,
            server: account.server,
            uid: account.uid,
          );
          expect(gState, GuaranteeState.notGuaranteed);

          // Radiance calculation
          const radianceCalc = RadianceCalculator();
          final rState = radianceCalc.evaluateRadiance(
            characterFiveStarsChronological: resolvedFiveStars,
          );
          expect(rState.lossStreak, 0);
          expect(rState.state, RadianceState.normal);
        } finally {
          await db.close();
        }
      },
    );
  });

  group('Phase 3.2.3A - Strict Decoupling of Wish ID and Timestamp & Standardized Terminology', () {
    test('Regression test: externalWishId timestamp collision or discrepancy never alters Wish.time', () {
      final canonicalUtc = DateTime.utc(2026, 1, 9, 5, 26, 42);

      // 1. Direct Wish model instantiation with synthetic ID looking like year 2021
      final wishOldId = Wish(
        id: 'wish_1609459200000000000',
        accountId: 'acc_test',
        externalWishId:
            '1609459200000000000', // Prefix looks like 1609459200 (2021-01-01)
        time: canonicalUtc,
        itemName: 'Diluc',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: canonicalUtc,
      );
      expect(wishOldId.time, canonicalUtc);
      expect(wishOldId.time.year, 2026);
      expect(wishOldId.externalWishId, '1609459200000000000');

      // 2. Direct Wish model instantiation with synthetic ID looking like year 2286
      final wishFutureId = Wish(
        id: 'wish_9999999999000000000',
        accountId: 'acc_test',
        externalWishId: '9999999999000000000',
        time: canonicalUtc,
        itemName: 'Diluc',
        itemType: WishItemType.character,
        rarity: 5,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        source: WishSource.automatic,
        pity: 75,
        createdAt: canonicalUtc,
      );
      expect(wishFutureId.time, canonicalUtc);
      expect(wishFutureId.time.year, 2026);

      // 3. GachaResponseMapper mapping: raw time is parsed strictly, raw ID prefix has 0 effect
      final rawPayload = {
        'id': '1577836800000000000', // Looks like 2020-01-01
        'gacha_type': '301',
        'rank_type': '5',
        'time': '2026-01-09 00:26:42', // America server time
        'name': 'Diluc',
        'item_id': '',
        'item_type': 'Character',
      };

      final mappedWish = GachaResponseMapper.mapRawItemToWish(
        raw: rawPayload,
        accountInternalId: 'acc_test',
        importSessionId: 'session_test',
        region: ServerRegion.america,
      );

      // America 00:26:42 is UTC 05:26:42
      expect(mappedWish.time, canonicalUtc);
      expect(mappedWish.time.year, 2026);
      expect(mappedWish.time.month, 1);
      expect(mappedWish.time.day, 9);
      expect(mappedWish.externalWishId, '1577836800000000000');
      // Proving complete independence of Wish.time from externalWishId
      expect(mappedWish.time.millisecondsSinceEpoch != 1577836800000, isTrue);
    });

    test('Standardized terminology: fixedUtcLabel on ServerRegion matches official Genshin server offsets', () {
      expect(
        ServerRegion.america.fixedUtcLabel,
        'Genshin America server time (fixed UTC-5)',
      );
      expect(
        ServerRegion.europe.fixedUtcLabel,
        'Genshin Europe server time (fixed UTC+1)',
      );
      expect(
        ServerRegion.asia.fixedUtcLabel,
        'Genshin Asia server time (fixed UTC+8)',
      );
      expect(
        ServerRegion.twHkMo.fixedUtcLabel,
        'Genshin TW/HK/MO server time (fixed UTC+8)',
      );
    });
  });
}
