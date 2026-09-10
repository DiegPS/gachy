// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/genshin/gacha_response_mapper.dart';
import 'package:wish_tracker/data/importers/genshin/log_sanitizer.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/services/statistics_calculator.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';
import 'package:wish_tracker/domain/services/radiance_calculator.dart';

void main() {
  test('Inspect local production SQLite database state', tags: ['local-machine'], () async {
    final db = await AppDatabase.createProduction();
    try {
      final accounts = await db.accountDao.getAllAccounts();
      print('=== LOCAL PRODUCTION DB INSPECTION ===');
      print('Accounts count: ${accounts.length}');
      for (final a in accounts) {
        print(
          'Account internalId: ${LogSanitizer.sanitizeUid(a.id)}, UID: ${LogSanitizer.maskUid(a.uid)}, Server: ${a.server}',
        );
      }

      // Check gacha_types
      final rows = await db
          .customSelect(
            'SELECT gacha_type, COUNT(*) as cnt FROM wishes GROUP BY gacha_type ORDER BY cnt DESC;',
          )
          .get();

      print('--- GACHA TYPES DISTRIBUTION ---');
      for (final r in rows) {
        final gType = r.read<String>('gacha_type');
        final count = r.read<int>('cnt');
        final mappedBanner = GachaResponseMapper.mapBannerType(gType);
        print(
          'raw gacha_type: $gType -> BannerType: ${mappedBanner.name} (${mappedBanner.displayName}) -> count: $count',
        );
      }

      final totalWishesRow = await db
          .customSelect('SELECT COUNT(*) as total FROM wishes;')
          .getSingle();
      print('Total wishes in SQLite: ${totalWishesRow.read<int>('total')}');

      // Check for credential leaks in all tables
      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';",
          )
          .get();
      int leakCount = 0;
      for (final t in tableRows) {
        final tableName = t.read<String>('name');
        final data = await db.customSelect('SELECT * FROM $tableName;').get();
        for (final row in data) {
          final rowStr = row.data.toString();
          if (rowStr.contains('authkey=') ||
              rowStr.contains('webview_gacha') ||
              rowStr.contains('authkey_ver')) {
            print('LEAK DETECTED in table $tableName: $rowStr');
            leakCount++;
          }
        }
      }
      final fiveStarRows = await db
          .customSelect(
            'SELECT time, item_name, gacha_type, rarity, pity, result FROM wishes WHERE rarity = 5 ORDER BY time ASC;',
          )
          .get();
      print('--- 5-STAR PULLS IN REAL DB (${fiveStarRows.length}) ---');
      for (final r in fiveStarRows) {
        print(
          '${r.read<String>('time')} | ${r.read<String>('item_name')} | gacha_type: ${r.read<String>('gacha_type')} | rarity: ${r.read<int>('rarity')} | pity: ${r.read<int>('pity')} | result: ${r.read<String>('result')}',
        );
      }

      print('Credential leak check: $leakCount leaks detected');
      print('======================================');
    } finally {
      await db.close();
    }
  });

  test(
    'Inspect real database through repositories and providers',
    tags: ['local-machine'],
    () async {
      final db = await AppDatabase.createProduction();
      try {
        final wishRepo = DriftWishRepository(db);
        final activeAccounts = await db.accountDao.getAllAccounts();
        final accountId = activeAccounts.first.id;

        final recentFiveStars = await wishRepo.getRecentFiveStars(
          accountId: accountId,
        );
        print(
          '=== RECENT 5★ FROM DRIFT WISH REPOSITORY (${recentFiveStars.length}) ===',
        );
        for (final w in recentFiveStars) {
          print(
            '${w.itemName} | Pity: ${w.pity} | 4★Pity: ${w.fourStarPity} | Banner: ${w.bannerType.name} | Result: ${w.result.name}',
          );
        }

        final allWishesAsc = (await wishRepo.getWishes(
          accountId: accountId,
          bannerType: BannerType.characterEvent,
          limit: 2000,
        )).reversed.toList();

        const statsCalc = StatisticsCalculator();
        final stats = statsCalc.computeStatistics(allWishesAsc);
        print('=== STATISTICS FOR CHARACTER EVENT ===');
        print(
          'Total: ${stats.totalWishes}, 5★: ${stats.totalFiveStars}, 4★: ${stats.totalFourStars}',
        );
        print(
          '50/50 Wins: ${stats.fiftyFiftyWins}, Losses: ${stats.fiftyFiftyLosses}, WinRate: ${stats.winRatePercentage}%',
        );

        const guaranteeCalc = GuaranteeCalculator();
        final gState = guaranteeCalc.determineGuaranteeState(
          wishesChronologicalAscending: allWishesAsc,
          bannerType: BannerType.characterEvent,
        );
        print('Guarantee State: $gState');

        const radianceCalc = RadianceCalculator();
        final fiveStars = allWishesAsc.where((w) => w.rarity == 5).toList();
        final rState = radianceCalc.evaluateRadiance(
          characterFiveStarsChronological: fiveStars,
        );
        print(
          'Radiance State: ${rState.state.name}, Counter: ${rState.counter}/${rState.max}',
        );
      } finally {
        await db.close();
      }
    },
  );
}
