import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_resource_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_planner_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_settings_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_backup_repository.dart';

import 'package:wish_tracker/domain/models/account.dart';
import 'package:wish_tracker/domain/models/app_settings.dart';
import 'package:wish_tracker/domain/models/backup_record.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/income_source.dart';
import 'package:wish_tracker/domain/models/planner_target.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/domain/services/resource_calculator.dart';

import 'package:drift/drift.dart' hide isNull, isNotNull;

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Drift SQLite Persistence Tests (Phase 2 Architecture)', () {
    late AppDatabase db;
    late DriftAccountRepository accountRepo;
    late DriftWishRepository wishRepo;
    late DriftResourceRepository resourceRepo;
    late DriftPlannerRepository plannerRepo;
    late DriftSettingsRepository settingsRepo;
    late DriftBackupRepository backupRepo;

    setUp(() {
      db = AppDatabase.forTesting();
      accountRepo = DriftAccountRepository(db);
      wishRepo = DriftWishRepository(db);
      resourceRepo = DriftResourceRepository(db);
      plannerRepo = DriftPlannerRepository(db);
      settingsRepo = DriftSettingsRepository(db);
      backupRepo = DriftBackupRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    // -------------------------------------------------------------
    // 1. Account Repository & Isolation Tests
    // -------------------------------------------------------------
    group('Account Repository', () {
      test(
        'Creates, retrieves, updates, and deletes accounts with isolation',
        () async {
          final acc1 = Account(
            internalId: 'acc_1',
            uid: '600111222',
            server: 'America',
            label: 'Main Profile',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          );

          final acc2 = Account(
            internalId: 'acc_2',
            uid: '700333444',
            server: 'Europe',
            label: 'Alt Profile',
            createdAt: DateTime.utc(2026, 1, 2),
            lastUsedAt: DateTime.utc(2026, 1, 2),
          );

          await accountRepo.createAccount(acc1);
          await accountRepo.createAccount(acc2);

          final all = await accountRepo.getAllAccounts();
          expect(all.length, 2);

          final fetched1 = await accountRepo.getAccountById('acc_1');
          expect(fetched1?.uid, '600111222');
          expect(fetched1?.server, 'America');
          expect(fetched1?.label, 'Main Profile');

          final updated1 = acc1.copyWith(label: 'Renamed Main');
          await accountRepo.updateAccount(updated1);
          final fetchedUpdated = await accountRepo.getAccountById('acc_1');
          expect(fetchedUpdated?.label, 'Renamed Main');

          // Setting active account updates lastActiveAccountId
          await accountRepo.setActiveAccount('acc_1');
          final active = await accountRepo.getActiveAccount();
          expect(active?.internalId, 'acc_1');

          // Deleting acc_1 falls back to acc_2
          await accountRepo.deleteAccount('acc_1');
          final afterDelete = await accountRepo.getAllAccounts();
          expect(afterDelete.length, 1);
          expect(afterDelete.first.internalId, 'acc_2');

          final newActive = await accountRepo.getActiveAccount();
          expect(newActive?.internalId, 'acc_2');
        },
      );

      test(
        'watchAllAccounts stream emits when accounts are modified',
        () async {
          final initialAccounts = await accountRepo.watchAllAccounts().first;
          expect(initialAccounts, isEmpty);

          final expectation = expectLater(
            accountRepo.watchAllAccounts(),
            emitsThrough(
              predicate<List<Account>>(
                (list) =>
                    list.length == 1 && list.first.internalId == 'acc_stream_1',
              ),
            ),
          );

          await accountRepo.createAccount(
            Account(
              internalId: 'acc_stream_1',
              uid: '800555666',
              server: 'Asia',
              label: 'Asia Stream Profile',
              createdAt: DateTime.now().toUtc(),
              lastUsedAt: DateTime.now().toUtc(),
            ),
          );

          await expectation;
        },
      );

      test(
        'rejects duplicate UID profiles at the canonical schema boundary',
        () async {
          final createdAt = DateTime.utc(2026, 1, 1);
          await accountRepo.createAccount(
            Account(
              internalId: 'first',
              uid: '600123456',
              server: 'America',
              label: 'First',
              createdAt: createdAt,
              lastUsedAt: createdAt,
            ),
          );

          await expectLater(
            accountRepo.createAccount(
              Account(
                internalId: 'duplicate',
                uid: '600123456',
                server: 'America',
                label: 'Duplicate',
                createdAt: createdAt,
                lastUsedAt: createdAt,
              ),
            ),
            throwsA(isA<SqliteException>()),
          );
        },
      );
    });

    // -------------------------------------------------------------
    // 2. Wish Repository, Deduplication, & Ordering Tests
    // -------------------------------------------------------------
    group('Wish Repository', () {
      setUp(() async {
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_wishes_1',
            uid: '600100100',
            server: 'America',
            label: 'Wish Acc 1',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_wishes_2',
            uid: '700200200',
            server: 'Europe',
            label: 'Wish Acc 2',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );
      });

      test('insertWish persists and watchWishes stream emits in chronological order', () async {
        final wish1 = Wish(
          id: 'w_1',
          accountId: 'acc_wishes_1',
          time: DateTime.utc(2026, 2, 1, 10, 0),
          itemName: 'Favonius Warbow',
          itemType: WishItemType.weapon,
          rarity: 4,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          bannerName: 'Character Event',
          source: WishSource.manual,
          pity: 1,
          createdAt: DateTime.utc(2026, 2, 1, 10, 0),
        );

        final wish2 = Wish(
          id: 'w_2',
          accountId: 'acc_wishes_1',
          time: DateTime.utc(2026, 2, 1, 10, 5),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          bannerName: 'Character Event',
          source: WishSource.manual,
          pity: 2,
          createdAt: DateTime.utc(2026, 2, 1, 10, 5),
        );

        await wishRepo.insertWish(wish1);
        await wishRepo.insertWish(wish2);

        final wishes = await wishRepo.getWishes(accountId: 'acc_wishes_1');
        // getWishes returns descending by default for history screen
        expect(wishes.length, 2);
        expect(wishes[0].id, 'w_2');
        expect(wishes[1].id, 'w_1');

        final count = await wishRepo.getWishCount(accountId: 'acc_wishes_1');
        expect(count, 2);
      });

      test('bulk insertMany handles deduplication and conflict detection transactionally', () async {
        final batch1 = [
          Wish(
            id: 'batch_1',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1001',
            time: DateTime.utc(2026, 3, 1, 12, 0),
            itemName: 'The Flute',
            itemType: WishItemType.weapon,
            rarity: 4,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 1,
            createdAt: DateTime.utc(2026, 3, 1, 12, 0),
          ),
          Wish(
            id: 'batch_2',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1002',
            time: DateTime.utc(2026, 3, 1, 12, 1),
            itemName: 'Ineffa',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 2,
            createdAt: DateTime.utc(2026, 3, 1, 12, 1),
          ),
        ];

        final res1 = await wishRepo.insertMany(batch1);
        expect(res1.detected, 2);
        expect(res1.inserted, 2);
        expect(res1.duplicates, 0);
        expect(res1.conflicts, 0);

        // Second batch: translated duplicate, one immutable identity conflict,
        // one intra-batch duplicate, and one new wish.
        final batch2 = [
          // Identical ext_1001 -> duplicate
          Wish(
            id: 'batch_1_dup',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1001',
            time: DateTime.utc(2026, 3, 1, 12, 0),
            itemName: 'The Flute',
            itemType: WishItemType.weapon,
            rarity: 4,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 1,
            createdAt: DateTime.utc(2026, 3, 1, 12, 0),
          ),
          // Same official ID and rarity with a localized name -> duplicate.
          Wish(
            id: 'batch_2_translated',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1002',
            time: DateTime.utc(2026, 3, 1, 12, 1),
            itemName: 'Raiden Shogun',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 2,
            createdAt: DateTime.utc(2026, 3, 1, 12, 1),
          ),
          // Same official ID with a different rarity -> genuine conflict.
          Wish(
            id: 'batch_1_conflict',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1001',
            time: DateTime.utc(2026, 3, 1, 12, 0),
            itemName: 'The Flute',
            itemType: WishItemType.weapon,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 1,
            createdAt: DateTime.utc(2026, 3, 1, 12, 0),
          ),
          // New wish ext_1003
          Wish(
            id: 'batch_3_new',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1003',
            time: DateTime.utc(2026, 3, 1, 12, 2),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 3,
            createdAt: DateTime.utc(2026, 3, 1, 12, 2),
          ),
          // Intra-batch duplicate of ext_1003
          Wish(
            id: 'batch_3_intra_dup',
            accountId: 'acc_wishes_1',
            externalWishId: 'ext_1003',
            time: DateTime.utc(2026, 3, 1, 12, 2),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: 3,
            createdAt: DateTime.utc(2026, 3, 1, 12, 2),
          ),
        ];

        final res2 = await wishRepo.insertMany(batch2);
        expect(res2.detected, 5);
        expect(res2.inserted, 1); // ext_1003 inserted once
        expect(
          res2.duplicates,
          3,
        ); // ext_1001 + translated ext_1002 + intra-batch
        expect(res2.conflicts, 1); // ext_1001 rarity conflict
        expect(res2.conflictDetails.length, 1);
        expect(res2.conflictDetails.first.externalWishId, 'ext_1001');
      });

      test('Strict account isolation: wishes from Account 1 never appear in Account 2', () async {
        final w1 = Wish(
          id: 'acc1_w1',
          accountId: 'acc_wishes_1',
          time: DateTime.utc(2026, 1, 1),
          itemName: 'Mona',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.manual,
          pity: 1,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        final w2 = Wish(
          id: 'acc2_w1',
          accountId: 'acc_wishes_2',
          time: DateTime.utc(2026, 1, 2),
          itemName: 'Jean',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.manual,
          pity: 1,
          createdAt: DateTime.utc(2026, 1, 2),
        );

        await wishRepo.insertWish(w1);
        await wishRepo.insertWish(w2);

        final listAcc1 = await wishRepo.getWishes(accountId: 'acc_wishes_1');
        final listAcc2 = await wishRepo.getWishes(accountId: 'acc_wishes_2');

        expect(listAcc1.length, 1);
        expect(listAcc1.first.itemName, 'Mona');

        expect(listAcc2.length, 1);
        expect(listAcc2.first.itemName, 'Jean');
      });

      test('Deletion and undo reinsertion work against SQLite', () async {
        final w = Wish(
          id: 'w_undo_test',
          accountId: 'acc_wishes_1',
          time: DateTime.utc(2026, 1, 1),
          itemName: 'Rust',
          itemType: WishItemType.weapon,
          rarity: 4,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          source: WishSource.manual,
          pity: 1,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        await wishRepo.insertWish(w);
        expect(await wishRepo.getWishCount(accountId: 'acc_wishes_1'), 1);

        await wishRepo.deleteWish(w.id);
        expect(await wishRepo.getWishCount(accountId: 'acc_wishes_1'), 0);

        // Reinsert exact same object (undo)
        await wishRepo.insertWish(w);
        expect(await wishRepo.getWishCount(accountId: 'acc_wishes_1'), 1);
      });
    });

    // -------------------------------------------------------------
    // 3. Resource Repository & Reactivity Tests
    // -------------------------------------------------------------
    group('Resource Repository', () {
      setUp(() async {
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_res_1',
            uid: '600999888',
            server: 'America',
            label: 'Res Acc',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );
      });

      test(
        'Saves, retrieves, and watchResources stream emits updates',
        () async {
          const initial = ResourceState(
            primogems: 12840,
            intertwinedFates: 14,
            acquaintFates: 5,
            starglitter: 38,
            genesisCrystals: 0,
          );

          await resourceRepo.saveResources('acc_res_1', initial);
          final loaded = await resourceRepo.getResources('acc_res_1');
          expect(loaded.primogems, 12840);
          expect(loaded.intertwinedFates, 14);

          // Test stream reactivity: modification 12840 -> 0 emits on stream
          final streamExpectation = expectLater(
            resourceRepo.watchResources('acc_res_1'),
            emitsThrough(
              predicate<ResourceState>(
                (res) => res.primogems == 0 && res.intertwinedFates == 20,
              ),
            ),
          );

          const updated = ResourceState(
            primogems: 0,
            intertwinedFates: 20,
            acquaintFates: 5,
            starglitter: 38,
            genesisCrystals: 0,
          );
          await resourceRepo.saveResources('acc_res_1', updated);

          await streamExpectation;
        },
      );
    });

    // -------------------------------------------------------------
    // 4. Planner Repository & Transactional Reordering Tests
    // -------------------------------------------------------------
    group('Planner Repository', () {
      setUp(() async {
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_plan_1',
            uid: '600444555',
            server: 'America',
            label: 'Planner Acc',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );
      });

      test('Saves targets and performs transactional reordering', () async {
        final t1 = PlannerTarget(
          id: 'target_1',
          accountId: 'acc_plan_1',
          name: 'Columbina',
          itemType: WishItemType.character,
          desiredState: 'C0',
          priority: TargetPriority.hardLock,
          estimatedDate: DateTime.utc(2026, 10, 1),
          orderIndex: 0,
        );

        final t2 = PlannerTarget(
          id: 'target_2',
          accountId: 'acc_plan_1',
          name: 'Mavuika',
          itemType: WishItemType.character,
          desiredState: 'C2',
          priority: TargetPriority.optional,
          estimatedDate: DateTime.utc(2026, 11, 1),
          orderIndex: 1,
        );

        await plannerRepo.saveTarget(t1);
        await plannerRepo.saveTarget(t2);

        var targets = await plannerRepo.getTargets('acc_plan_1');
        expect(targets.length, 2);
        expect(targets[0].name, 'Columbina');
        expect(targets[1].name, 'Mavuika');

        // Swap order transactionally
        await plannerRepo.reorderTargets('acc_plan_1', [
          'target_2',
          'target_1',
        ]);

        targets = await plannerRepo.getTargets('acc_plan_1');
        expect(targets[0].name, 'Mavuika');
        expect(targets[0].orderIndex, 0);
        expect(targets[1].name, 'Columbina');
        expect(targets[1].orderIndex, 1);
      });

      test('Saves, streams, and deletes income sources', () async {
        final source = IncomeSource(
          id: 'inc_1',
          name: 'Daily Commissions',
          amount: 60,
          frequency: IncomeFrequency.daily,
          startDate: DateTime.utc(2026, 1, 1),
          endDate: DateTime.utc(2026, 12, 31),
        );

        await plannerRepo.saveIncomeSource('acc_plan_1', source);

        final list = await plannerRepo.getIncomeSources('acc_plan_1');
        expect(list.length, 1);
        expect(list.first.amount, 60);

        await plannerRepo.deleteIncomeSource('inc_1');
        final after = await plannerRepo.getIncomeSources('acc_plan_1');
        expect(after, isEmpty);
      });
    });

    // -------------------------------------------------------------
    // 5. Settings Repository & Global Preferences Tests
    // -------------------------------------------------------------
    group('Settings Repository', () {
      test('Persists and retrieves application settings', () async {
        const settings = AppSettings(
          themePreference: AppThemePreference.light,
          language: AppLanguage.spanish,
          collapseSidebar: true,
          isAutoBackupEnabled: true,
          maxManualSnapshots: 15,
        );

        await settingsRepo.saveSettings(settings);
        final loaded = await settingsRepo.getSettings();

        expect(loaded.themePreference, AppThemePreference.light);
        expect(loaded.language, AppLanguage.spanish);
        expect(loaded.collapseSidebar, true);
        expect(loaded.maxManualSnapshots, 15);
      });
    });

    // -------------------------------------------------------------
    // 6. Backup Repository & Point-in-time Snapshot Tests
    // -------------------------------------------------------------
    group('Backup Repository', () {
      test('Creates, retrieves, exports JSON, and deletes snapshots', () async {
        final snapshot = await backupRepo.createSnapshot(
          type: BackupType.manual,
          note: 'Pre-banner backup',
        );

        expect(snapshot.note, 'Pre-banner backup');
        expect(snapshot.type, BackupType.manual);

        final list = await backupRepo.getSnapshots();
        expect(list.length, 1);
        expect(list.first.id, snapshot.id);

        final jsonExport = await backupRepo.exportBackupJson();
        expect(jsonExport.contains('WishiBackup'), isTrue);

        final isValid = await backupRepo.importBackupJson(jsonExport);
        expect(isValid, isTrue);

        await backupRepo.deleteSnapshot(snapshot.id);
        final afterDelete = await backupRepo.getSnapshots();
        expect(afterDelete, hasLength(1));
        expect(afterDelete.single.type, BackupType.beforeRestore);
        expect(afterDelete.single.filePath, isNotNull);
      });
    });

    // -------------------------------------------------------------
    // 6. Foreign Key CASCADE Deletion Test (Section 23 & 54)
    // -------------------------------------------------------------
    group('Foreign Key Cascade Integrity', () {
      test('Deleting an account cascades to all dependent tables', () async {
        const accId = 'acc_cascade_test';
        await accountRepo.createAccount(
          Account(
            internalId: accId,
            uid: '600999999',
            server: 'America',
            label: 'Cascade Acc',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );

        // Add dependent data across tables
        await wishRepo.insertWish(
          Wish(
            id: 'wish_cascade_1',
            accountId: accId,
            time: DateTime.utc(2026, 1, 1),
            itemName: 'Mona',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.manual,
            pity: 1,
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        );

        await resourceRepo.saveResources(
          accId,
          const ResourceState(primogems: 5000),
        );

        await plannerRepo.saveTarget(
          PlannerTarget(
            id: 'target_cascade_1',
            accountId: accId,
            name: 'Ineffa',
            itemType: WishItemType.character,
            desiredState: 'C0',
            priority: TargetPriority.hardLock,
            estimatedDate: DateTime.utc(2026, 5, 1),
          ),
        );

        await plannerRepo.saveIncomeSource(
          accId,
          IncomeSource(
            id: 'income_cascade_1',
            name: 'Events',
            amount: 1000,
            frequency: IncomeFrequency.perPatch,
            startDate: DateTime.utc(2026, 1, 1),
            endDate: DateTime.utc(2026, 2, 1),
          ),
        );

        // Verify all exist before account deletion
        expect(await wishRepo.getWishCount(accountId: accId), 1);
        final resBefore = await resourceRepo.getResources(accId);
        expect(resBefore.primogems, 5000);
        final targetsBefore = await plannerRepo.getTargets(accId);
        expect(targetsBefore.length, 1);
        final incomeBefore = await plannerRepo.getIncomeSources(accId);
        expect(incomeBefore.length, 1);

        // Delete account
        await accountRepo.deleteAccount(accId);

        // Verify account is gone
        expect(await accountRepo.getAccountById(accId), isNull);

        // Verify cascade delete worked across all dependent tables
        expect(await wishRepo.getWishCount(accountId: accId), 0);
        final resAfter = await resourceRepo.getResources(accId);
        expect(resAfter.primogems, 0);
        final targetsAfter = await plannerRepo.getTargets(accId);
        expect(targetsAfter, isEmpty);
        final incomeAfter = await plannerRepo.getIncomeSources(accId);
        expect(incomeAfter, isEmpty);
      });
    });

    // -------------------------------------------------------------
    // 7. Persistence Across DB Close and Reopen (Section 35)
    // -------------------------------------------------------------
    group('Persistence Across Reopen', () {
      test('Simulates app restart: writes, closes DB, reopens same DB file, verifies data and derivation', () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'wish_tracker_restart_test_',
        );
        final dbFilePath = p.join(tempDir.path, 'restart_test.db');
        final dbFile = File(dbFilePath);

        try {
          // --- STEP 1: First Run (Process A) ---
          final db1 = AppDatabase(NativeDatabase(dbFile));
          final accRepo1 = DriftAccountRepository(db1);
          final wRepo1 = DriftWishRepository(db1);
          final resRepo1 = DriftResourceRepository(db1);
          final planRepo1 = DriftPlannerRepository(db1);
          final setRepo1 = DriftSettingsRepository(db1);

          await accRepo1.createAccount(
            Account(
              internalId: 'acc_restart_main',
              uid: '600888777',
              server: 'America',
              label: 'Persistent Traveler',
              createdAt: DateTime.utc(2026, 1, 1),
              lastUsedAt: DateTime.utc(2026, 1, 1),
            ),
          );
          await accRepo1.setActiveAccount('acc_restart_main');

          // Architectural Note: This test explicitly pre-seeds an exact 139-pull chronological history:
          // 75 3★ weapons + 1 standard 5★ Mona (at pull 76, losing 50/50) + 63 non-5★ pulls (Debate Clubs).
          // Pity 63 is dynamically derived from these 63 consecutive pulls following Mona, NOT from a single pull.
          final wishes = <Wish>[];
          // 1. Five star Mona at pull 76
          for (int i = 1; i <= 75; i++) {
            wishes.add(
              Wish(
                id: 'pre_mona_$i',
                accountId: 'acc_restart_main',
                time: DateTime.utc(2026, 1, 1, 0, i),
                itemName: 'Cool Steel',
                itemType: WishItemType.weapon,
                rarity: 3,
                gachaType: '301',
                bannerType: BannerType.characterEvent,
                source: WishSource.uigf,
                pity: i,
                createdAt: DateTime.utc(2026, 1, 1, 0, i),
              ),
            );
          }
          wishes.add(
            Wish(
              id: 'mona_pull',
              accountId: 'acc_restart_main',
              time: DateTime.utc(2026, 1, 1, 1, 20),
              itemName: 'Mona', // Standard 5★ character (Lost 50/50)
              itemType: WishItemType.character,
              rarity: 5,
              gachaType: '301',
              bannerType: BannerType.characterEvent,
              source: WishSource.uigf,
              pity: 76,
              createdAt: DateTime.utc(2026, 1, 1, 1, 20),
            ),
          );

          // 2. 63 pulls after Mona towards next 5★
          for (int i = 1; i <= 63; i++) {
            wishes.add(
              Wish(
                id: 'post_mona_$i',
                accountId: 'acc_restart_main',
                time: DateTime.utc(2026, 1, 2, 0, i),
                itemName: 'Debate Club',
                itemType: WishItemType.weapon,
                rarity: 3,
                gachaType: '301',
                bannerType: BannerType.characterEvent,
                source: WishSource.uigf,
                pity: i,
                createdAt: DateTime.utc(2026, 1, 2, 0, i),
              ),
            );
          }

          await wRepo1.insertMany(wishes);

          // Save raw resources: 12,840 primogems + 14 fates
          await resRepo1.saveResources(
            'acc_restart_main',
            const ResourceState(
              primogems: 12840,
              intertwinedFates: 14,
              starglitter: 38,
            ),
          );

          // Save planner target
          await planRepo1.saveTarget(
            PlannerTarget(
              id: 'target_restart_1',
              accountId: 'acc_restart_main',
              name: 'Columbina',
              itemType: WishItemType.character,
              desiredState: 'C0',
              priority: TargetPriority.hardLock,
              estimatedDate: DateTime.utc(2026, 10, 1),
            ),
          );

          // Save settings
          await setRepo1.saveSettings(
            const AppSettings(isDarkMode: true, language: AppLanguage.spanish),
          );

          // Close database connection completely (app termination)
          await db1.close();

          // --- STEP 2: Second Run (Process B - App Relaunch) ---
          final db2 = AppDatabase(NativeDatabase(dbFile));
          final accRepo2 = DriftAccountRepository(db2);
          final wRepo2 = DriftWishRepository(db2);
          final resRepo2 = DriftResourceRepository(db2);
          final planRepo2 = DriftPlannerRepository(db2);
          final setRepo2 = DriftSettingsRepository(db2);

          // 1. Account persists and remains active
          final activeAcc = await accRepo2.getActiveAccount();
          expect(activeAcc, isNotNull);
          expect(activeAcc!.internalId, 'acc_restart_main');
          expect(activeAcc.label, 'Persistent Traveler');

          // 2. Wishes persist
          final loadedWishes = await wRepo2.getWishes(
            accountId: 'acc_restart_main',
            limit: 200,
          );
          expect(loadedWishes.length, 76 + 63);

          // 3. Pity and Guarantee are recalculated dynamically from persisted raw wishes
          const pityCalc = PityCalculator();
          final pityResult = pityCalc.calculatePityChain(
            wishesChronologicalAscending: loadedWishes.reversed.toList(),
            bannerType: BannerType.characterEvent,
          );
          expect(
            pityResult.currentPity,
            63,
            reason: 'Pity must derive exactly 63 without storing mutable pity column',
          );

          // 4. Resources persist and ResourceCalculator derives 94 executable wishes
          final rawResources = await resRepo2.getResources('acc_restart_main');
          expect(rawResources.primogems, 12840);
          expect(rawResources.intertwinedFates, 14);

          const resCalc = ResourceCalculator();
          final summary = resCalc.calculateSummary(rawResources);
          expect(
            summary.executableWishes,
            94,
            reason: '12840 / 160 + 14 = 94 executable wishes',
          );
          expect(summary.primogemRemainder, 40);

          // 5. Planner targets persist
          final targets = await planRepo2.getTargets('acc_restart_main');
          expect(targets.length, 1);
          expect(targets.first.name, 'Columbina');

          // 6. Settings persist
          final loadedSettings = await setRepo2.getSettings();
          expect(loadedSettings.isDarkMode, true);
          expect(loadedSettings.language, AppLanguage.spanish);

          await db2.close();
        } finally {
          await Future.delayed(const Duration(milliseconds: 50));
          try {
            if (await tempDir.exists()) {
              await tempDir.delete(recursive: true);
            }
          } catch (_) {
            // OS lock fallback
          }
        }
      });
    });

    // -------------------------------------------------------------
    // 8. Canonical Schema Infrastructure
    // -------------------------------------------------------------
    group('Canonical Schema Infrastructure', () {
      test(
        'Database initializes at schemaVersion 1 with foreign keys enabled',
        () async {
          expect(db.schemaVersion, 1);

          // Verify foreign_keys pragma is enabled
          final fkResult = await db
              .customSelect('PRAGMA foreign_keys;')
              .getSingle();
          final fkValue = fkResult.data.values.first;
          expect(fkValue, 1, reason: 'Foreign keys must be ON');

          // Health metrics check
          final health = await db.getHealthInfo();
          expect(health.canOpen, true);
          expect(health.schemaVersion, 1);
        },
      );
    });

    // -------------------------------------------------------------
    // 9. Edge Cases & Enhanced Architecture Verification
    // -------------------------------------------------------------
    group('Edge Cases & Advanced Verification', () {
      test('Updating active account properties emits updated account on watchActiveAccount', () async {
        final acc = Account(
          internalId: 'acc_update_test',
          uid: '600111999',
          server: 'America',
          label: 'Initial Label',
          createdAt: DateTime.utc(2026, 1, 1),
          lastUsedAt: DateTime.utc(2026, 1, 1),
        );
        await accountRepo.createAccount(acc);
        await accountRepo.setActiveAccount('acc_update_test');

        final activeInitial = await accountRepo.getActiveAccount();
        expect(activeInitial?.label, 'Initial Label');

        final expectation = expectLater(
          accountRepo.watchActiveAccount(),
          emitsThrough(
            predicate<Account?>((a) => a?.label == 'Renamed Traveler'),
          ),
        );

        final updated = acc.copyWith(label: 'Renamed Traveler');
        await accountRepo.updateAccount(updated);

        await expectation;
      });

      test(
        'Multi-account batch insertion isolates deduplication per account',
        () async {
          await accountRepo.createAccount(
            Account(
              internalId: 'acc_batch_A',
              uid: '600000001',
              server: 'America',
              label: 'Batch Acc A',
              createdAt: DateTime.utc(2026, 1, 1),
              lastUsedAt: DateTime.utc(2026, 1, 1),
            ),
          );
          await accountRepo.createAccount(
            Account(
              internalId: 'acc_batch_B',
              uid: '700000002',
              server: 'Europe',
              label: 'Batch Acc B',
              createdAt: DateTime.utc(2026, 1, 1),
              lastUsedAt: DateTime.utc(2026, 1, 1),
            ),
          );

          // Batch containing same externalWishId for two different accounts
          final mixedBatch = [
            Wish(
              id: 'batch_A_1',
              accountId: 'acc_batch_A',
              externalWishId: 'ext_common_101',
              time: DateTime.utc(2026, 4, 1),
              itemName: 'Mona',
              itemType: WishItemType.character,
              rarity: 5,
              gachaType: '301',
              bannerType: BannerType.characterEvent,
              source: WishSource.uigf,
              pity: 1,
              createdAt: DateTime.utc(2026, 4, 1),
            ),
            Wish(
              id: 'batch_B_1',
              accountId: 'acc_batch_B',
              externalWishId: 'ext_common_101',
              time: DateTime.utc(2026, 4, 1),
              itemName: 'Jean',
              itemType: WishItemType.character,
              rarity: 5,
              gachaType: '301',
              bannerType: BannerType.characterEvent,
              source: WishSource.uigf,
              pity: 1,
              createdAt: DateTime.utc(2026, 4, 1),
            ),
          ];

          final result1 = await wishRepo.insertMany(mixedBatch);
          expect(
            result1.inserted,
            2,
            reason: 'Both accounts should insert their wish even if externalWishId is identical across accounts',
          );
          expect(result1.duplicates, 0);
          expect(result1.conflicts, 0);

          // Re-inserting the same mixed batch detects duplicates for both accounts independently
          final result2 = await wishRepo.insertMany(mixedBatch);
          expect(result2.inserted, 0);
          expect(result2.duplicates, 2);
          expect(result2.conflicts, 0);
        },
      );

      test('Large batch (>500 items) chunks external ID queries without SQLite variable overflow', () async {
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_large_batch',
            uid: '600000003',
            server: 'America',
            label: 'Large Batch Acc',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );

        const count = 600;
        final largeBatch = List.generate(
          count,
          (i) => Wish(
            id: 'large_wish_$i',
            accountId: 'acc_large_batch',
            externalWishId: 'ext_large_$i',
            time: DateTime.utc(2026, 1, 1).add(Duration(minutes: i)),
            itemName: 'Debate Club',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: (i % 80) + 1,
            createdAt: DateTime.utc(2026, 1, 1).add(Duration(minutes: i)),
          ),
        );

        final result = await wishRepo.insertMany(largeBatch);
        expect(result.inserted, count);

        // Re-inserting all 600 should chunk safely and report 600 duplicates
        final duplicateResult = await wishRepo.insertMany(largeBatch);
        expect(duplicateResult.duplicates, count);
        expect(duplicateResult.inserted, 0);
      });

      test('Resource repository clamps negative currencies to zero', () async {
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_negative_res',
            uid: '600000004',
            server: 'America',
            label: 'Negative Res Acc',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );

        const invalid = ResourceState(
          primogems: -500,
          intertwinedFates: -10,
          acquaintFates: -5,
          starglitter: -20,
          genesisCrystals: -100,
        );

        await resourceRepo.saveResources('acc_negative_res', invalid);
        final loaded = await resourceRepo.getResources('acc_negative_res');

        expect(loaded.primogems, 0);
        expect(loaded.intertwinedFates, 0);
        expect(loaded.acquaintFates, 0);
        expect(loaded.starglitter, 0);
        expect(loaded.genesisCrystals, 0);
      });

      test('Deterministic ordering: simultaneous 10-pull wishes order predictably by ID tie-breaker', () async {
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_ten_pull',
            uid: '600000005',
            server: 'America',
            label: 'Ten Pull Acc',
            createdAt: DateTime.utc(2026, 1, 1),
            lastUsedAt: DateTime.utc(2026, 1, 1),
          ),
        );

        final pullTime = DateTime.utc(2026, 5, 1, 12, 0, 0);
        final tenPull = List.generate(
          10,
          (i) => Wish(
            id: 'pull_${(10 - i).toString().padLeft(2, '0')}', // Inverted IDs
            accountId: 'acc_ten_pull',
            externalWishId: 'ext_pull_${i.toString().padLeft(2, '0')}',
            time: pullTime, // Identical time for all 10
            itemName: 'Item $i',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: i + 1,
            createdAt: pullTime,
          ),
        );

        await wishRepo.insertMany(tenPull);

        // Ascending query should be strictly ordered by externalWishId/id
        final asc = await wishRepo.watchWishes('acc_ten_pull').first;
        expect(asc.length, 10);
        for (int i = 0; i < 9; i++) {
          expect(
            asc[i].externalWishId!.compareTo(asc[i + 1].externalWishId!),
            lessThanOrEqualTo(0),
          );
        }

        // Descending history uses the stable internal id as its cursor
        // tie-breaker; this prevents skipped or duplicated rows.
        final desc = await wishRepo.getWishes(
          accountId: 'acc_ten_pull',
          limit: 10,
        );
        expect(desc.length, 10);
        for (int i = 0; i < 9; i++) {
          expect(desc[i].id.compareTo(desc[i + 1].id), greaterThanOrEqualTo(0));
        }
      });
    });
  });
}
