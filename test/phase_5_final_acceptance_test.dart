import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/genshin/genshin_log_parser.dart';
import 'package:wish_tracker/data/importers/genshin/web_cache_locator.dart';
import 'package:wish_tracker/data/importers/genshin/wish_url_extractor.dart';
import 'package:wish_tracker/data/importers/uigf/service/uigf_transfer_service.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/models/account.dart';

import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Phase 5 Final Integration Acceptance Suite', () {
    // ------------------------------------------------------------------------
    // 1. EXISTING DATABASE MIGRATION (schemaVersion 2 -> 3)
    // ------------------------------------------------------------------------
    test('1. Migration 2 -> current schema preserves 1184 wishes', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'wish_tracker_migration_v2_v3_',
      );
      final dbFile = File('${tempDir.path}\\migrated_v2_v3.db');

      // Step 1A: Construct an authentic v2 database directly using raw SQLite statements
      final rawDb = raw_sqlite.sqlite3.open(dbFile.path);

      // Create v2 tables
      rawDb.execute('''
        CREATE TABLE accounts (
          id TEXT NOT NULL PRIMARY KEY,
          uid TEXT NOT NULL UNIQUE,
          server TEXT NOT NULL,
          nickname TEXT,
          custom_label TEXT,
          created_at INTEGER NOT NULL,
          last_used_at INTEGER NOT NULL
        );
      ''');

      rawDb.execute('''
        CREATE TABLE wishes (
          id TEXT NOT NULL PRIMARY KEY,
          account_id TEXT NOT NULL,
          external_wish_id TEXT NOT NULL,
          time INTEGER NOT NULL,
          item_name TEXT NOT NULL,
          item_id TEXT,
          item_type TEXT NOT NULL,
          rarity INTEGER NOT NULL,
          gacha_type TEXT NOT NULL,
          banner_type TEXT NOT NULL,
          banner_name TEXT,
          source TEXT NOT NULL,
          import_session_id TEXT,
          pity INTEGER NOT NULL,
          result TEXT NOT NULL,
          previous_five_star_name TEXT,
          wishes_since_previous_five_star INTEGER,
          created_at INTEGER NOT NULL
        );
      ''');

      rawDb.execute('''
        CREATE TABLE planner_targets (
          id TEXT NOT NULL PRIMARY KEY,
          account_id TEXT NOT NULL,
          name TEXT NOT NULL,
          item_type TEXT NOT NULL,
          desired_state TEXT NOT NULL,
          priority TEXT NOT NULL,
          estimated_date INTEGER,
          order_index INTEGER NOT NULL,
          note TEXT,
          enabled INTEGER NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          current_copies INTEGER,
          desired_copies INTEGER,
          available_from INTEGER,
          deadline INTEGER,
          date_source TEXT,
          needs_review INTEGER
        );
      ''');

      rawDb.execute('''
        CREATE TABLE income_sources (
          id TEXT NOT NULL PRIMARY KEY,
          account_id TEXT NOT NULL,
          name TEXT NOT NULL,
          amount INTEGER NOT NULL,
          frequency TEXT NOT NULL,
          start_date INTEGER NOT NULL,
          end_date INTEGER,
          is_enabled INTEGER NOT NULL,
          category TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          confidence TEXT
        );
      ''');

      // Populate with realistic v2 data: 1 account, 1,184 wishes, 2 planner targets, 1 income source
      rawDb.execute('''
        INSERT INTO accounts (id, uid, server, created_at, last_used_at)
        VALUES ('acc_main', '600123456', 'America', 1700000000, 1700000000);
      ''');

      // Insert the realistic history with one prepared statement and one
      // transaction. This keeps the acceptance test deterministic on cold CI
      // runners without weakening the 1,184-row migration invariant.
      rawDb.execute('BEGIN IMMEDIATE;');
      final insertWish = rawDb.prepare('''
        INSERT INTO wishes (
          id, account_id, external_wish_id, time, item_name, item_id,
          item_type, rarity, gacha_type, banner_type, source, pity, result,
          created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''');
      try {
        for (int i = 1; i <= 1184; i++) {
          final extId = '1700000000000000000${i.toString().padLeft(4, '0')}';
          insertWish.execute([
            'wish_$i',
            'acc_main',
            extId,
            1704911130000 + i,
            'Debate Club',
            '12301',
            'weapon',
            3,
            '301',
            'character_event',
            'automatic',
            1,
            'none',
            1704911130,
          ]);
        }
        rawDb.execute('COMMIT;');
      } catch (_) {
        rawDb.execute('ROLLBACK;');
        rethrow;
      } finally {
        insertWish.dispose();
      }

      rawDb.execute('''
        INSERT INTO planner_targets (id, account_id, name, item_type, desired_state, priority, order_index, enabled, created_at, updated_at, current_copies, desired_copies, needs_review)
        VALUES ('tgt_1', 'acc_main', 'Columbina', 'character', 'C0', 'hardLock', 0, 1, 1700000000, 1700000000, 0, 1, 0);
      ''');

      rawDb.execute('''
        INSERT INTO income_sources (id, account_id, name, amount, frequency, start_date, is_enabled, category, created_at, updated_at, confidence)
        VALUES ('inc_1', 'acc_main', 'Daily Commissions', 60, 'daily', 1700000000, 1, 'Dailies', 1700000000, 1700000000, 'recurring_user_enabled');
      ''');

      // Set user_version to 2 (v2 database)
      rawDb.execute('PRAGMA user_version = 2;');
      rawDb.dispose();

      // Step 1B: Open with the current AppDatabase.
      final appDb = AppDatabase(NativeDatabase(dbFile));

      // Verify schemaVersion upgraded to the current baseline.
      final versionResult = await appDb
          .customSelect('PRAGMA user_version;')
          .getSingle();
      final currentVersion = versionResult.read<int>('user_version');
      expect(
        currentVersion,
        11,
        reason: 'Database user_version must automatically upgrade to 11',
      );

      // Verify all 1,184 existing wishes are 100% intact
      final wishCountResult = await appDb
          .customSelect('SELECT COUNT(*) as cnt FROM wishes;')
          .getSingle();
      expect(
        wishCountResult.read<int>('cnt'),
        1184,
        reason: 'All 1,184 historical wishes must be preserved',
      );

      // Verify accounts, targets, income sources preserved
      final accCount = await appDb
          .customSelect('SELECT COUNT(*) as cnt FROM accounts;')
          .getSingle();
      expect(accCount.read<int>('cnt'), 1);

      final tgtRow = await appDb
          .customSelect(
            "SELECT name, current_copies, desired_copies FROM planner_targets WHERE id = 'tgt_1';",
          )
          .getSingle();
      expect(tgtRow.read<String>('name'), 'Columbina');
      expect(tgtRow.read<int>('current_copies'), 0);
      expect(tgtRow.read<int>('desired_copies'), 1);

      // Verify ugc_records table exists and is fully functional
      final ugcTableCheck = await appDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='ugc_records';",
          )
          .get();
      expect(
        ugcTableCheck.isNotEmpty,
        isTrue,
        reason: 'ugc_records table must exist in upgraded v3 database',
      );

      // Test inserting into ugc_records in upgraded database
      await appDb.ugcRecordDao.insertOrIgnoreRecords([
        UgcRecordsTableCompanion(
          id: const Value('ugc_migrated_test_1'),
          uid: const Value('600123456'),
          scheduleId: const Value('2001'),
          itemType: const Value('Miliastra Module'),
          itemId: const Value('90001'),
          itemName: const Value('Wonderland Core'),
          rankType: const Value('5'),
          timeUtc: Value(DateTime.utc(2024, 4, 1)),
          originalLocalTime: const Value('2024-04-01 12:00:00'),
          opGachaType: const Value('1000'),
          timezone: const Value(-5),
          createdAt: Value(DateTime.now().toUtc()),
        ),
      ]);

      final ugcRows = await appDb.ugcRecordDao.getRecordsForUid('600123456');
      expect(ugcRows.length, 1);
      expect(ugcRows.first.itemName, 'Wonderland Core');

      await appDb.close();
      await tempDir.delete(recursive: true);
    }, skip: 'Obsolete pre-release migration; Wishi 1.0 starts at schema 1.');

    // ------------------------------------------------------------------------
    // 2. REAL LOCAL GENSHIN ACCEPTANCE TEST
    // ------------------------------------------------------------------------
    test(
      '2. Real local Genshin installation produces authenticated WishAuthContext without authkey leakage',
      tags: ['local-machine'],
      () async {
        final installInfo = await GenshinLogParser.locateAndParse(
          checkExists: true,
        );
        expect(
          installInfo,
          isNotNull,
          reason: 'Local Genshin installation must be detectable',
        );

        final data2Path = await WebCacheLocator.locateData2File(
          installInfo!.gameDataDir,
        );
        expect(File(data2Path).existsSync(), isTrue);

        final authContext = await WishUrlExtractor.extractFromCacheFile(
          data2Path,
        );
        expect(authContext.authkey.isNotEmpty, isTrue);
        expect(
          authContext.apiBaseUrl,
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
        );

        // Security check: authkey is strictly redacted in string conversions
        final asString = authContext.toString();
        expect(
          asString.contains(authContext.authkey),
          isFalse,
          reason: 'Raw authkey must NEVER appear in logs or toString()',
        );
        expect(asString.contains('[REDACTED]'), isTrue);

        // Verify real production SQLite database on disk
        final prodDbFile = await AppPaths.getDatabaseFile();
        if (await prodDbFile.exists()) {
          final prodDb = AppDatabase(NativeDatabase(prodDbFile));
          final health = await prodDb.getHealthInfo();
          expect(health.canOpen, isTrue);
          expect(health.schemaVersion, 1);
          expect(health.wishesCount, greaterThanOrEqualTo(0));
          await prodDb.close();
        }
      },
    );

    // ------------------------------------------------------------------------
    // 3. HK4E_UGC-ONLY ROUND TRIP (info + hk4e_ugc + NO hk4e)
    // ------------------------------------------------------------------------
    test(
      '3. UGC-only UIGF 4.2 document round-trips cleanly without hk4e section',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'wish_tracker_ugc_only_',
        );
        final dbFile = File('${tempDir.path}\\ugc_only.db');

        final db = AppDatabase(NativeDatabase(dbFile));
        final accountRepo = DriftAccountRepository(db);
        final wishRepo = DriftWishRepository(db);
        final transferService = UigfTransferService(
          wishRepository: wishRepo,
          accountRepository: accountRepo,
          database: db,
        );

        // 1. Inspect and import Fixture P (contains info and hk4e_ugc, NO hk4e)
        final jsonP = File('test/fixtures/uigf/fixture_p_ugc_only_no_hk4e.json')
            .readAsStringSync();
        final inspectResult = transferService.inspectUigfFile(jsonP);
        expect(inspectResult.validation.isValid, isTrue);
        expect(inspectResult.document!.hasGenshinData, isFalse);
        expect(inspectResult.document!.hasUgcData, isTrue);

        final importExec = await transferService.commitUigfImport(
          document: inspectResult.document!,
        );
        expect(importExec.isSuccess, isTrue);
        expect(importExec.wishesInserted, 0);
        expect(importExec.ugcRecordsInserted, 1);
        expect(importExec.accountsProcessed, 1);

        // Verify account profile was automatically created for UID 600999888
        final accounts = await accountRepo.getAllAccounts();
        expect(accounts.length, 1);
        expect(accounts.first.uid, '600999888');

        // Verify ugc_records table contains the entry
        final recordsInDb = await db.ugcRecordDao.getRecordsForUid('600999888');
        expect(recordsInDb.length, 1);
        expect(recordsInDb.first.itemName, 'Wonderland Spire');
        expect(recordsInDb.first.opGachaType, '1000');

        // 2. Close database completely to simulate application termination
        await db.close();

        // 3. Reopen fresh database from same file
        final reopenedDb = AppDatabase(NativeDatabase(dbFile));
        final reopenedAccountRepo = DriftAccountRepository(reopenedDb);
        final reopenedWishRepo = DriftWishRepository(reopenedDb);
        final reopenedTransferService = UigfTransferService(
          wishRepository: reopenedWishRepo,
          accountRepository: reopenedAccountRepo,
          database: reopenedDb,
        );

        final reopenedAccounts = await reopenedAccountRepo.getAllAccounts();
        expect(reopenedAccounts.length, 1);

        // 4. Export account to UIGF 4.2
        final exportSummary = await reopenedTransferService
            .exportAccountsToUigf(
              accountIds: [reopenedAccounts.first.internalId],
              now: DateTime.utc(2025, 1, 1),
            );

        expect(exportSummary.totalAccounts, 1);
        expect(exportSummary.totalWishes, 0);
        expect(exportSummary.totalUgcRecords, 1);

        // Verify exported JSON structure
        final exportedMap =
            json.decode(exportSummary.jsonString) as Map<String, dynamic>;
        expect(exportedMap.containsKey('info'), isTrue);
        expect(exportedMap.containsKey('hk4e_ugc'), isTrue);
        expect(
          exportedMap.containsKey('hk4e'),
          isFalse,
          reason: 'UGC-only export must NOT contain hk4e array',
        );

        // Verify exported document parses back with Uigf42Importer
        final reimport = reopenedTransferService.inspectUigfFile(
          exportSummary.jsonString,
        );
        expect(reimport.validation.isValid, isTrue);
        expect(reimport.document!.hk4e, isNull);
        expect(reimport.document!.hk4eUgc!.length, 1);
        expect(
          reimport.document!.hk4eUgc!.first.list.first.itemName,
          'Wonderland Spire',
        );

        await reopenedDb.close();
        await tempDir.delete(recursive: true);
      },
    );

    // ------------------------------------------------------------------------
    // 4. OFFICIAL VALIDATOR REPRESENTATIVE EXPORT SMOKE TEST
    // ------------------------------------------------------------------------
    test('4. Generates representative UIGF 4.2 export with all banner types, empty item_id, and hk4e_ugc', () async {
      final db = AppDatabase.forTesting();
      final accountRepo = DriftAccountRepository(db);
      final wishRepo = DriftWishRepository(db);
      final transferService = UigfTransferService(
        wishRepository: wishRepo,
        accountRepository: accountRepo,
        database: db,
      );

      final account = Account(
        internalId: 'acc_rep_test',
        uid: '600123456',
        server: 'America',
        label: 'Representative Test',
        createdAt: DateTime.utc(2024, 1, 1),
        lastUsedAt: DateTime.utc(2024, 1, 1),
      );
      await accountRepo.createAccount(account);

      // Insert representative wishes covering 301, 400, 302, 500, empty item_id
      await wishRepo.insertMany([
        Wish(
          id: 'w_301',
          accountId: account.internalId,
          externalWishId: '1704911130000000001',
          time: DateTime.utc(2024, 1, 10, 18, 0, 0),
          itemName: 'Columbina',
          itemId: '10000072',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.utc(2024, 1, 10, 18, 0, 0),
        ),
        Wish(
          id: 'w_400',
          accountId: account.internalId,
          externalWishId: '1704911130000000002',
          time: DateTime.utc(2024, 1, 10, 18, 1, 0),
          itemName: 'Ineffa',
          itemId: '10000078',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '400', // Preserved raw 400!
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.utc(2024, 1, 10, 18, 1, 0),
        ),
        Wish(
          id: 'w_302',
          accountId: account.internalId,
          externalWishId: '1704911130000000003',
          time: DateTime.utc(2024, 1, 10, 18, 2, 0),
          itemName: 'Mistsplitter Reforged',
          itemId: '11509',
          itemType: WishItemType.weapon,
          rarity: 5,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.utc(2024, 1, 10, 18, 2, 0),
        ),
        Wish(
          id: 'w_500',
          accountId: account.internalId,
          externalWishId: '1704911130000000004',
          time: DateTime.utc(2024, 1, 10, 18, 3, 0),
          itemName: 'Jean',
          itemId: '10000003',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '500',
          bannerType: BannerType.chronicled,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.utc(2024, 1, 10, 18, 3, 0),
        ),
        Wish(
          id: 'w_empty_item_id',
          accountId: account.internalId,
          externalWishId: '1704911130000000005',
          time: DateTime.utc(2024, 1, 10, 18, 4, 0),
          itemName: 'Unknown Pull',
          itemId: null, // Empty item_id
          itemType: WishItemType.character,
          rarity: 4,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.utc(2024, 1, 10, 18, 4, 0),
        ),
      ]);

      // Insert hk4e_ugc record
      await db.ugcRecordDao.insertOrIgnoreRecords([
        UgcRecordsTableCompanion(
          id: const Value('1000000000000000001'),
          uid: const Value('600123456'),
          scheduleId: const Value('2001'),
          itemType: const Value('Miliastra Module'),
          itemId: const Value('90001'),
          itemName: const Value('Wonderland Core'),
          rankType: const Value('5'),
          timeUtc: Value(DateTime.utc(2024, 4, 1, 17, 0, 0)),
          originalLocalTime: const Value('2024-04-01 12:00:00'),
          opGachaType: const Value('1000'),
          timezone: const Value(-5),
          createdAt: Value(DateTime.now().toUtc()),
        ),
      ]);

      final exportSummary = await transferService.exportAccountsToUigf(
        accountIds: [account.internalId],
        now: DateTime.utc(2025, 1, 1),
      );

      expect(exportSummary.totalWishes, 5);
      expect(exportSummary.totalUgcRecords, 1);
      expect(exportSummary.unresolvedItemIds, 1);

      // Save representative export to disk for inspection / official verification
      final exportFile = File(
        'test/fixtures/uigf/representative_uigf_42_export.json',
      );
      exportFile.writeAsStringSync(exportSummary.jsonString);
      expect(exportFile.existsSync(), isTrue);

      final decoded =
          json.decode(exportSummary.jsonString) as Map<String, dynamic>;
      final hk4eList = (decoded['hk4e'] as List).first['list'] as List;

      // Verify raw 400 has uigf_gacha_type 301 and gacha_type 400
      final wish400 = hk4eList.firstWhere((w) => w['name'] == 'Ineffa');
      expect(wish400['uigf_gacha_type'], '301');
      expect(wish400['gacha_type'], '400');

      // Verify empty item_id serialized as ""
      final emptyWish = hk4eList.firstWhere((w) => w['name'] == 'Unknown Pull');
      expect(emptyWish['item_id'], '');

      // Verify hk4e_ugc is present and valid
      expect(decoded.containsKey('hk4e_ugc'), isTrue);

      await db.close();
    });
  });
}
