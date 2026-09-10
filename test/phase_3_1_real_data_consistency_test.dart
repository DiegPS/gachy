@Tags(['local-machine'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/database/database_provider.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/features/accounts/providers/account_provider.dart';
import 'package:wish_tracker/features/overview/providers/overview_provider.dart';
import 'package:wish_tracker/features/statistics/providers/statistics_provider.dart';
import 'package:wish_tracker/features/wishes/providers/wish_history_provider.dart';

void main() {
  group('Phase 3.1 - Real Production DB Consistency & Zero Mock Injection', () {
    late AppDatabase db;
    late DriftAccountRepository accountRepo;
    late DriftWishRepository wishRepo;

    setUp(() async {
      db = await AppDatabase.createProduction();
      accountRepo = DriftAccountRepository(db);
      wishRepo = DriftWishRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('1. Row Count: Wish History row count == repository row count == SQLite count', () async {
      final active = await accountRepo.getActiveAccount();
      expect(active, isNotNull);
      final accountId = active!.internalId;

      final repoCount = await wishRepo.getWishCount(accountId: accountId);
      final rawCountRow = await db
          .customSelect(
            'SELECT COUNT(*) as total FROM wishes WHERE account_id = ?;',
            variables: [Variable<String>(accountId)],
          )
          .getSingle();
      final rawCount = rawCountRow.read<int>('total');

      expect(repoCount, rawCount);
      expect(repoCount, greaterThan(0));
    });

    test(
      '2. Pity & Timeline: Derived from real persisted wishes, not mock values',
      () async {
        final active = await accountRepo.getActiveAccount();
        final accountId = active!.internalId;

        final allCharWishesAsc = (await wishRepo.getWishes(
          accountId: accountId,
          bannerType: BannerType.characterEvent,
          limit: 2000,
        )).reversed.toList();

        expect(allCharWishesAsc, isNotEmpty);

        const pityCalc = PityCalculator();
        final pityResult = pityCalc.calculatePityChain(
          wishesChronologicalAscending: allCharWishesAsc,
          bannerType: BannerType.characterEvent,
        );

        expect(pityResult.currentPity, inInclusiveRange(0, 89));
        expect(pityResult.fourStarPity, inInclusiveRange(0, 9));

        final fiveStars = pityResult.wishesWithCalculatedPity
            .where((w) => w.rarity == 5)
            .toList();
        expect(fiveStars, isNotEmpty);
        expect(
          fiveStars.every((wish) => wish.pity >= 1 && wish.pity <= 90),
          isTrue,
        );
      },
    );

    test(
      '3. Statistics totals derived identically from persisted wishes',
      () async {
        final active = await accountRepo.getActiveAccount();
        final accountId = active!.internalId;

        final allCharWishesAsc = (await wishRepo.getWishes(
          accountId: accountId,
          bannerType: BannerType.characterEvent,
          limit: 2000,
        )).reversed.toList();

        const statsCalc = StatisticsCalculator();
        final stats = statsCalc.computeStatistics(allCharWishesAsc);

        expect(stats.totalWishes, allCharWishesAsc.length);
        expect(
          stats.totalFiveStars,
          allCharWishesAsc.where((wish) => wish.rarity == 5).length,
        );
        expect(
          stats.totalFourStars,
          allCharWishesAsc.where((wish) => wish.rarity == 4).length,
        );
        expect(stats.distributionBuckets.isNotEmpty, isTrue);
      },
    );

    test('4. Production Riverpod ProviderScope: Overview and Wishes screens use real DB, zero mock leak', () async {
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      // Listen to keep alive
      container.listen(activeAccountProvider, (previous, next) {});
      container.listen(allWishesForAccountProvider, (previous, next) {});

      // Wait for account and wishes streams
      final activeDb = await accountRepo.getActiveAccount();
      expect(activeDb, isNotNull);
      expect(activeDb!.uid, isNotEmpty);
      expect(activeDb.maskedUid, isNot(activeDb.uid));

      // Stream wishes
      final wishes = await container.read(allWishesForAccountProvider.future);
      final persistedCount = await wishRepo.getWishCount(
        accountId: activeDb.internalId,
      );
      expect(wishes.length, persistedCount);

      // Overview state derivation
      final chronologicalWishes = wishes.toList()
        ..sort((a, b) {
          final timeComparison = a.time.compareTo(b.time);
          if (timeComparison != 0) return timeComparison;
          return (a.externalWishId ?? a.id).compareTo(b.externalWishId ?? b.id);
        });
      final expectedCharacterPity = const PityCalculator().calculatePityChain(
        wishesChronologicalAscending: chronologicalWishes,
        bannerType: BannerType.characterEvent,
        server: activeDb.server,
        uid: activeDb.uid,
      );
      final overview = container.read(overviewProvider);
      expect(
        overview.characterPity.currentPity,
        expectedCharacterPity.currentPity,
      );
      expect(
        overview.characterPity.fourStarPity,
        expectedCharacterPity.fourStarPity,
      );

      // Statistics state derivation
      final stats = container.read(statisticsProvider);
      expect(stats.totalWishes, wishes.length);
      expect(stats.totalFiveStars, greaterThan(0));
    });

    test('5. Credential Zero Persistence Check on Production DB', () async {
      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';",
          )
          .get();

      final forbidden = ['authkey=', 'webview_gacha', 'authkey_ver='];
      for (final t in tableRows) {
        final tableName = t.read<String>('name');
        final rows = await db.customSelect('SELECT * FROM $tableName;').get();
        for (final row in rows) {
          final rowStr = row.data.toString();
          for (final f in forbidden) {
            expect(
              rowStr.contains(f),
              isFalse,
              reason:
                  'Forbidden credential pattern "$f" found in production table "$tableName"',
            );
          }
        }
      }
    });
  });
}
