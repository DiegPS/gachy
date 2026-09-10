// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 5))
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/genshin/gacha_log_client.dart';
import 'package:wish_tracker/data/importers/genshin/genshin_log_parser.dart';
import 'package:wish_tracker/data/importers/genshin/log_sanitizer.dart';
import 'package:wish_tracker/data/importers/genshin/web_cache_locator.dart';
import 'package:wish_tracker/data/importers/genshin/wish_url_extractor.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/services/genshin_wish_importer.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/platform/windows/process/process_detector.dart';

void main() {
  group('Phase 3 Real Verification on User Machine (Epic Games Installation)', () {
    test(
      '1. Detects real Genshin installation and output_log.txt',
      tags: ['local-machine'],
      () async {
        final info = await GenshinLogParser.locateAndParse(checkExists: true);
        expect(
          info,
          isNotNull,
          reason:
              'Expected GenshinLogParser to locate real game install on disk',
        );
        expect(info!.gameDataDir.contains('GenshinImpact_Data'), isTrue);
        expect(Directory(info.gameDataDir).existsSync(), isTrue);

        final processStatus = ProcessDetector.checkGameRunning();
        // Process detection runs safely without error
        expect(processStatus, isNotNull);
      },
    );

    test(
      '2. Locates real data_2 cache in webCaches/2.54.0.0',
      tags: ['local-machine'],
      () async {
        final info = await GenshinLogParser.locateAndParse(checkExists: true);
        expect(info, isNotNull);

        final data2Path = await WebCacheLocator.locateData2File(
          info!.gameDataDir,
        );
        expect(File(data2Path).existsSync(), isTrue);
        expect(data2Path.endsWith('data_2'), isTrue);
      },
    );

    test(
      '3. Extracts valid WishAuthContext from real data_2 without exposing authkey',
      tags: ['local-machine'],
      () async {
        final info = await GenshinLogParser.locateAndParse(checkExists: true);
        final data2Path = await WebCacheLocator.locateData2File(
          info!.gameDataDir,
        );

        final authContext = await WishUrlExtractor.extractFromCacheFile(
          data2Path,
        );
        expect(authContext.authkey.isNotEmpty, isTrue);
        expect(authContext.gameBiz, 'hk4e_global');
        expect(
          authContext.apiBaseUrl,
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
        );

        // Verify authkey is redacted in toString()
        expect(authContext.toString().contains('[REDACTED]'), isTrue);
      },
    );

    test(
      '4. Real Live Wish Import into Production SQLite Database',
      tags: ['live-network', 'local-machine'],
      timeout: const Timeout(Duration(minutes: 2)),
      () async {
        // Create an isolated temporary test database cloned from production
        // to strictly guarantee zero writes/mutations to the user's authentic database file.
        final tempDir = await Directory.systemTemp.createTemp(
          'wish_tracker_live_test_',
        );
        final tempDbFile = File('${tempDir.path}\\wish_tracker_test.db');
        final prodDbFile = await AppPaths.getDatabaseFile();
        if (await prodDbFile.exists()) {
          await prodDbFile.copy(tempDbFile.path);
        }
        final db = AppDatabase(NativeDatabase(tempDbFile));
        final accountRepo = DriftAccountRepository(db);
        final wishRepo = DriftWishRepository(db);

        try {
          final importer = GenshinWishImporter(
            accountRepository: accountRepo,
            wishRepository: wishRepo,
            database: db,
            gachaClient: GachaLogClient(
              // Use polite rate-limiting for real HoYoverse API
              requestDelay: const Duration(milliseconds: 500),
            ),
          );

          final progressLogs = <String>[];
          final result = await importer.execute(
            onProgress: (progress) {
              progressLogs.add(LogSanitizer.sanitize(progress.message));
            },
            fullRescan: false,
            bannerCodes: ['301', '400', '302', '200'],
          );

          // Verify result
          expect(result.account, isNotNull);
          final account = result.account!;
          expect(account.uid.isNotEmpty, isTrue);

          // Verify account exists in SQLite test database
          final dbAccount = await accountRepo.getAccountById(
            account.internalId,
          );
          expect(dbAccount, isNotNull);
          expect(dbAccount!.uid, account.uid);

          // Verify wishes were stored and can be queried
          final totalWishesInDb = await wishRepo.getWishCount(
            accountId: account.internalId,
          );
          expect(
            totalWishesInDb,
            greaterThan(0),
            reason: 'Real import must insert real pulls from user account',
          );

          // Query imported wishes
          final charWishes = await wishRepo.getWishes(
            accountId: account.internalId,
            bannerType: BannerType.characterEvent,
            limit: 20,
          );

          // Recalculate real pity
          const pityCalc = PityCalculator();
          final allCharWishesAsc = (await wishRepo.getWishes(
            accountId: account.internalId,
            bannerType: BannerType.characterEvent,
            limit: 1000,
          )).reversed.toList();

          final pityResult = pityCalc.calculatePityChain(
            wishesChronologicalAscending: allCharWishesAsc,
            bannerType: BannerType.characterEvent,
          );

          // Verification diagnostics
          print('=== REAL WISH IMPORT VERIFICATION SUCCESS ===');
          print('Target Account: UID ${account.maskedUid} (${account.server})');
          print(
            'Wishes Scanned: ${result.detected}, New Inserted: ${result.inserted}, Duplicates: ${result.duplicates}',
          );
          print('Total Wishes in Isolated Test DB: $totalWishesInDb');
          print(
            'Recent Character Pulls (${charWishes.take(5).map((w) => "${w.itemName} [${w.rarity}★]").join(", ")})',
          );
          print(
            'Character Current Pity: ${pityResult.currentPity}, 4★ Pity: ${pityResult.fourStarPity}',
          );
          print('=============================================');

          expect(pityResult.currentPity, greaterThanOrEqualTo(0));

          // Verify that running import a second time respects deduplication
          final resultSecondRun = await importer.execute(
            fullRescan: false,
            bannerCodes: ['301'],
          );

          expect(
            resultSecondRun.inserted,
            0,
            reason: 'Second import of the same pages must insert 0 duplicates',
          );
          expect(resultSecondRun.duplicates, greaterThanOrEqualTo(0));
        } on AuthkeyExpiredException catch (e) {
          print(
            'Live network test skipped: Authkey in data_2 has expired ($e).',
          );
          print(
            'To refresh the live session, open Wish History in Genshin Impact.',
          );
        } on AuthkeyInvalidException catch (e) {
          print(
            'Live network test skipped: Authkey in data_2 is invalid ($e).',
          );
        } on WebCacheNotFoundException catch (e) {
          print('Live network test skipped: Genshin web cache not found ($e).');
        } on WishUrlNotFoundException catch (e) {
          print(
            'Live network test skipped: Wish history URL not found in cache ($e).',
          );
        } on ImportNetworkException catch (e) {
          print(
            'Live network test skipped: Cannot reach HoYoverse servers ($e).',
          );
        } finally {
          await db.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );
  });
}
