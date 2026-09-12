import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/importers/genshin/gacha_log_client.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/data/repositories/drift/drift_wish_repository.dart';
import 'package:gachy/domain/models/account.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/models/wish_auth_context.dart';
import 'package:gachy/core/paths/app_paths.dart';
import 'package:gachy/data/repositories/drift/drift_backup_repository.dart';
import 'package:gachy/domain/models/backup_record.dart';
import 'package:gachy/domain/services/genshin_wish_importer.dart';
import 'package:gachy/domain/services/pity_calculator.dart';

void main() {
  group('Phase 3.1 Audit - Import Correctness & Edge Cases (A-H + Historical Preservation)', () {
    late AppDatabase db;
    late DriftAccountRepository accountRepo;
    late DriftWishRepository wishRepo;

    setUp(() async {
      db = AppDatabase.forTesting();
      accountRepo = DriftAccountRepository(db);
      wishRepo = DriftWishRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    Map<String, dynamic> makeRawWish({
      required String id,
      required String gachaType,
      required String name,
      required String itemType,
      required int rankType,
      required String time,
      String uid = '600654321',
    }) {
      return {
        'uid': uid,
        'gacha_type': gachaType,
        'time': time,
        'name': name,
        'item_type': itemType,
        'rank_type': rankType.toString(),
        'id': id,
      };
    }

    final testAuthContext = WishAuthContext(
      apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
      authkey: 'SECRET_AUTHKEY_MUST_NEVER_BE_SAVED_12345',
      gameBiz: 'hk4e_global',
    );

    // =========================================================================
    // Scenario A: Complete previous import + no new wishes
    // =========================================================================
    test('Scenario A: Complete previous import + no new wishes -> 0 inserted, all marked duplicates', () async {
      final page1Wishes = [
        makeRawWish(
          id: '1002',
          gachaType: '301',
          name: 'Columbina',
          itemType: 'Character',
          rankType: 5,
          time: '2026-03-02 12:00:00',
        ),
        makeRawWish(
          id: '1001',
          gachaType: '301',
          name: 'Rust',
          itemType: 'Weapon',
          rankType: 4,
          time: '2026-03-02 11:00:00',
        ),
      ];

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        final gachaType = request.url.queryParameters['gacha_type'];
        if (gachaType == '301' && endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {'list': page1Wishes},
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      // Run 1: initial import
      final res1 = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res1.inserted, 2);
      expect(res1.duplicates, 0);

      // Run 2: immediate second import with no new wishes
      final res2 = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res2.detected, 2);
      expect(
        res2.inserted,
        0,
        reason: 'Zero wishes must be inserted on duplicate rerun',
      );
      expect(
        res2.duplicates,
        2,
        reason: 'All scanned wishes must be flagged as duplicates',
      );

      final active = await accountRepo.getActiveAccount();
      final totalInDb = await wishRepo.getWishCount(
        accountId: active!.internalId,
      );
      expect(totalInDb, 2);
    });

    // =========================================================================
    // Scenario B: Complete previous import + 20 new wishes
    // =========================================================================
    test('Scenario B: Complete previous import + 20 new wishes -> 20 inserted, older marked duplicates', () async {
      final oldWishes = List.generate(
        20,
        (i) => makeRawWish(
          id: (1000 + i).toString(),
          gachaType: '301',
          name: 'Cool Steel',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-02-01 10:00:00',
        ),
      );

      final newWishes = List.generate(
        20,
        (i) => makeRawWish(
          id: (2000 + i).toString(),
          gachaType: '301',
          name: 'Debate Club',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-01 10:00:00',
        ),
      );

      int callCount = 0;
      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        final gachaType = request.url.queryParameters['gacha_type'];
        if (gachaType == '301') {
          if (callCount == 0) {
            // First run: only old wishes
            if (endId == '0') {
              return http.Response(
                json.encode({
                  'retcode': 0,
                  'data': {'list': oldWishes},
                }),
                200,
              );
            }
          } else {
            // Second run: new wishes on page 1, old wishes on page 2
            if (endId == '0') {
              return http.Response(
                json.encode({
                  'retcode': 0,
                  'data': {'list': newWishes},
                }),
                200,
              );
            } else if (endId == newWishes.last['id'].toString()) {
              return http.Response(
                json.encode({
                  'retcode': 0,
                  'data': {'list': oldWishes},
                }),
                200,
              );
            }
          }
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res1 = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res1.inserted, 20);
      callCount++;

      final res2 = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res2.detected, 40);
      expect(res2.inserted, 20);
      expect(res2.duplicates, 20);

      final active = await accountRepo.getActiveAccount();
      final totalInDb = await wishRepo.getWishCount(
        accountId: active!.internalId,
      );
      expect(totalInDb, 40);
    });

    // =========================================================================
    // Scenario C: Previous import was interrupted halfway through
    // =========================================================================
    test('Scenario C: Previous import interrupted halfway -> second import completes the scan and does NOT early-stop on page 1', () async {
      // Remote has Page 1 (20 wishes) and Page 2 (20 wishes).
      // Suppose run 1 saved Page 1 only (e.g. was interrupted before saving Page 2).
      final page1 = List.generate(
        20,
        (i) => makeRawWish(
          id: (3000 + i).toString(),
          gachaType: '301',
          name: 'Page 1 Item',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-02 10:00:00',
        ),
      );

      final page2 = List.generate(
        20,
        (i) => makeRawWish(
          id: (2000 + i).toString(),
          gachaType: '301',
          name: 'Page 2 Item',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-01 10:00:00',
        ),
      );

      // Simulate partial previous state: Page 1 already in DB
      final account = Account(
        internalId: 'acc_600654321',
        uid: '600654321',
        server: 'America',
        label: 'UID 600******21 (America)',
        createdAt: DateTime.now(),
        lastUsedAt: DateTime.now(),
      );
      await accountRepo.createAccount(account);
      await accountRepo.setActiveAccount(account.internalId);

      for (final raw in page1) {
        await wishRepo.insertWish(
          Wish(
            id: 'wish_${raw['id']}',
            accountId: account.internalId,
            externalWishId: raw['id'].toString(),
            time: DateTime.parse(raw['time'] as String),
            itemName: raw['name'] as String,
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 1,
            createdAt: DateTime.now(),
          ),
        );
      }

      // DB now has only 20 wishes (Page 1)
      expect(await wishRepo.getWishCount(accountId: account.internalId), 20);

      // Now run import against full remote endpoint providing Page 1 and Page 2
      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        final gachaType = request.url.queryParameters['gacha_type'];
        if (gachaType == '301') {
          if (endId == '0') {
            return http.Response(
              json.encode({
                'retcode': 0,
                'data': {'list': page1},
              }),
              200,
            );
          } else if (endId == page1.last['id'].toString()) {
            return http.Response(
              json.encode({
                'retcode': 0,
                'data': {'list': page2},
              }),
              200,
            );
          }
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );

      // CRITICAL PROOF: It must NOT have stopped after Page 1!
      // It scanned both pages (40 items), recognized 20 duplicates, and inserted 20 new wishes!
      expect(res.detected, 40, reason: 'Must scan both Page 1 and Page 2');
      expect(res.duplicates, 20, reason: 'Page 1 items are duplicates');
      expect(res.inserted, 20, reason: 'Page 2 items must be inserted');

      final totalInDb = await wishRepo.getWishCount(
        accountId: account.internalId,
      );
      expect(totalInDb, 40, reason: 'All 40 wishes must now exist in DB');
    });

    // =========================================================================
    // Scenario D: Database contains a gap in historical IDs
    // =========================================================================
    test('Scenario D: Database contains a gap in historical IDs -> full scan fills the missing gap', () async {
      // Remote has 3 pages: 1 (newest), 2 (middle), 3 (oldest).
      // DB already has Page 1 and Page 3, but Page 2 was missing.
      final p1 = List.generate(
        10,
        (i) => makeRawWish(
          id: '300$i',
          gachaType: '301',
          name: 'P1 Item',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-03 10:00:00',
        ),
      );
      final p2 = List.generate(
        10,
        (i) => makeRawWish(
          id: '200$i',
          gachaType: '301',
          name: 'Gap Item',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-02 10:00:00',
        ),
      );
      final p3 = List.generate(
        10,
        (i) => makeRawWish(
          id: '100$i',
          gachaType: '301',
          name: 'P3 Item',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-01 10:00:00',
        ),
      );

      final account = Account(
        internalId: 'acc_600654321',
        uid: '600654321',
        server: 'America',
        label: 'UID 600******21 (America)',
        createdAt: DateTime.now(),
        lastUsedAt: DateTime.now(),
      );
      await accountRepo.createAccount(account);
      await accountRepo.setActiveAccount(account.internalId);

      // Insert P1 and P3 into DB, leaving P2 as a gap
      for (final raw in [...p1, ...p3]) {
        await wishRepo.insertWish(
          Wish(
            id: 'wish_${raw['id']}',
            accountId: account.internalId,
            externalWishId: raw['id'].toString(),
            time: DateTime.parse(raw['time'] as String),
            itemName: raw['name'] as String,
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 1,
            createdAt: DateTime.now(),
          ),
        );
      }
      expect(await wishRepo.getWishCount(accountId: account.internalId), 20);

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {'list': p1},
            }),
            200,
          );
        } else if (endId == p1.last['id'].toString()) {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {'list': p2},
            }),
            200,
          );
        } else if (endId == p2.last['id'].toString()) {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {'list': p3},
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res.detected, 30);
      expect(
        res.inserted,
        10,
        reason: 'The 10 missing gap items must be inserted',
      );
      expect(res.duplicates, 20);

      final totalInDb = await wishRepo.getWishCount(
        accountId: account.internalId,
      );
      expect(totalInDb, 30);
    });

    // =========================================================================
    // Scenario E: A manual wish was deleted from the middle of imported history
    // =========================================================================
    test('Scenario E: Deleted wish from middle -> re-import re-fetches from remote window and restores it', () async {
      final w1 = makeRawWish(
        id: '5003',
        gachaType: '301',
        name: 'Columbina',
        itemType: 'Character',
        rankType: 5,
        time: '2026-03-03 10:00:00',
      );
      final w2 = makeRawWish(
        id: '5002',
        gachaType: '301',
        name: 'Rust',
        itemType: 'Weapon',
        rankType: 4,
        time: '2026-03-02 10:00:00',
      );
      final w3 = makeRawWish(
        id: '5001',
        gachaType: '301',
        name: 'Cool Steel',
        itemType: 'Weapon',
        rankType: 3,
        time: '2026-03-01 10:00:00',
      );

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {
                'list': [w1, w2, w3],
              },
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      // Import initial 3 wishes
      await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      final active = await accountRepo.getActiveAccount();
      expect(await wishRepo.getWishCount(accountId: active!.internalId), 3);

      // User deletes the middle wish. Internal IDs are game/account namespaced;
      // the original HoYoverse ID remains the stable external identifier.
      final imported = await wishRepo.getWishes(accountId: active.internalId);
      final rust = imported.singleWhere(
        (wish) => wish.externalWishId == '5002',
      );
      await wishRepo.deleteWish(rust.id);
      expect(await wishRepo.getWishCount(accountId: active.internalId), 2);

      // Re-run import
      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res.detected, 3);
      expect(res.inserted, 1, reason: 'The deleted wish must be restored');
      expect(res.duplicates, 2);

      expect(await wishRepo.getWishCount(accountId: active.internalId), 3);
    });

    // =========================================================================
    // Scenario F: UIGF imported old wishes but not latest contiguous range
    // =========================================================================
    test('Scenario F: UIGF imported old wishes -> remote import merges latest contiguous range without deleting UIGF', () async {
      final account = Account(
        internalId: 'acc_600654321',
        uid: '600654321',
        server: 'America',
        label: 'UID 600******21 (America)',
        createdAt: DateTime.now(),
        lastUsedAt: DateTime.now(),
      );
      await accountRepo.createAccount(account);
      await accountRepo.setActiveAccount(account.internalId);

      // 10 older UIGF wishes
      for (int i = 0; i < 10; i++) {
        await wishRepo.insertWish(
          Wish(
            id: 'uigf_wish_$i',
            accountId: account.internalId,
            externalWishId: '10000$i',
            time: DateTime.utc(2024, 6, 1, 10, i),
            itemName: 'UIGF Archived Bow',
            itemType: WishItemType.weapon,
            rarity: 3,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.uigf,
            pity: i + 1,
            createdAt: DateTime.now(),
          ),
        );
      }
      expect(await wishRepo.getWishCount(accountId: account.internalId), 10);

      // Remote endpoint has 15 newer wishes from 2026
      final remoteWishes = List.generate(
        15,
        (i) => makeRawWish(
          id: '20000$i',
          gachaType: '301',
          name: 'New 2026 Pull',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-01 12:00:00',
        ),
      );

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {'list': remoteWishes},
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res.inserted, 15);
      expect(res.duplicates, 0);

      // Total must be 10 UIGF + 15 new = 25
      final totalInDb = await wishRepo.getWishCount(
        accountId: account.internalId,
      );
      expect(totalInDb, 25);
    });

    // =========================================================================
    // Scenario G: One banner is complete but another banner is incomplete
    // =========================================================================
    test('Scenario G: One banner complete (301), another incomplete (302) -> both scanned and 302 completes', () async {
      final banner301Wishes = [
        makeRawWish(
          id: '301_01',
          gachaType: '301',
          name: 'Columbina',
          itemType: 'Character',
          rankType: 5,
          time: '2026-03-01 10:00:00',
        ),
      ];

      final banner302Page1 = [
        makeRawWish(
          id: '302_01',
          gachaType: '302',
          name: 'Weapon P1',
          itemType: 'Weapon',
          rankType: 4,
          time: '2026-03-02 10:00:00',
        ),
      ];
      final banner302Page2 = [
        makeRawWish(
          id: '302_02',
          gachaType: '302',
          name: 'Weapon P2',
          itemType: 'Weapon',
          rankType: 5,
          time: '2026-03-01 10:00:00',
        ),
      ];

      final mockClient = MockClient((request) async {
        final gachaType = request.url.queryParameters['gacha_type'];
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (gachaType == '301') {
          if (endId == '0') {
            return http.Response(
              json.encode({
                'retcode': 0,
                'data': {'list': banner301Wishes},
              }),
              200,
            );
          }
        } else if (gachaType == '302') {
          if (endId == '0') {
            return http.Response(
              json.encode({
                'retcode': 0,
                'data': {'list': banner302Page1},
              }),
              200,
            );
          } else if (endId == '302_01') {
            return http.Response(
              json.encode({
                'retcode': 0,
                'data': {'list': banner302Page2},
              }),
              200,
            );
          }
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      // Pre-seed 301 and 302_01 in DB
      final activeAccount = Account(
        internalId: 'acc_600654321',
        uid: '600654321',
        server: 'America',
        label: 'UID 600******21 (America)',
        createdAt: DateTime.now(),
        lastUsedAt: DateTime.now(),
      );
      await accountRepo.createAccount(activeAccount);
      await accountRepo.setActiveAccount(activeAccount.internalId);

      await wishRepo.insertWish(
        Wish(
          id: 'wish_301_01',
          accountId: activeAccount.internalId,
          externalWishId: '301_01',
          time: DateTime.parse('2026-03-01 10:00:00'),
          itemName: 'Columbina',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.now(),
        ),
      );

      await wishRepo.insertWish(
        Wish(
          id: 'wish_302_01',
          accountId: activeAccount.internalId,
          externalWishId: '302_01',
          time: DateTime.parse('2026-03-02 10:00:00'),
          itemName: 'Weapon P1',
          itemType: WishItemType.weapon,
          rarity: 4,
          gachaType: '302',
          bannerType: BannerType.weaponEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime.now(),
        ),
      );

      expect(
        await wishRepo.getWishCount(accountId: activeAccount.internalId),
        2,
      );

      // Run import for both banners
      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301', '302'],
      );
      expect(res.detected, 3);
      expect(res.duplicates, 2);
      expect(
        res.inserted,
        1,
        reason: '302_02 must be inserted to complete banner 302',
      );

      final totalInDb = await wishRepo.getWishCount(
        accountId: activeAccount.internalId,
      );
      expect(totalInDb, 3);
    });

    // =========================================================================
    // Scenario H: Character Event 301 and 400 coexist
    // =========================================================================
    test('Scenario H: Character Event 301 and 400 coexist -> both fetched and share pity', () async {
      // Pull 1 on 301 (3★), Pull 2 on 400 (3★), Pull 3 on 301 (5★)
      final pull1 = makeRawWish(
        id: '6001',
        gachaType: '301',
        name: 'Debate Club',
        itemType: 'Weapon',
        rankType: 3,
        time: '2026-03-01 10:00:00',
      );
      final pull2 = makeRawWish(
        id: '6002',
        gachaType: '400',
        name: 'Harbinger of Dawn',
        itemType: 'Weapon',
        rankType: 3,
        time: '2026-03-01 10:01:00',
      );
      final pull3 = makeRawWish(
        id: '6003',
        gachaType: '301',
        name: 'Columbina',
        itemType: 'Character',
        rankType: 5,
        time: '2026-03-01 10:02:00',
      );

      final mockClient = MockClient((request) async {
        final gachaType = request.url.queryParameters['gacha_type'];
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (gachaType == '301' && endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {
                'list': [pull3, pull1],
              },
            }),
            200,
          );
        } else if (gachaType == '400' && endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {
                'list': [pull2],
              },
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301', '400'],
      );
      expect(res.detected, 3);
      expect(res.inserted, 3);

      final active = await accountRepo.getActiveAccount();
      final allCharWishesAsc = (await wishRepo.getWishes(
        accountId: active!.internalId,
        bannerType: BannerType.characterEvent,
        limit: 100,
      )).reversed.toList();

      expect(allCharWishesAsc.length, 3);
      // Verify pity sequence across coexisting 301 and 400
      const pityCalc = PityCalculator();
      final chain = pityCalc.calculatePityChain(
        wishesChronologicalAscending: allCharWishesAsc,
        bannerType: BannerType.characterEvent,
      );

      // Columbina was pull #3 overall in character event pool
      final fiveStar = chain.wishesWithCalculatedPity.firstWhere(
        (w) => w.itemName == 'Columbina',
      );
      expect(
        fiveStar.pity,
        3,
        reason: 'Pity must be shared across 301 and 400 banners',
      );
    });

    // =========================================================================
    // Scenario 5: Historical Preservation (MERGE, never SYNC-AND-DELETE)
    // =========================================================================
    test('Requirement 5: Historical Preservation -> Remote returns 500, SQLite retains 1,184 older wishes', () async {
      final account = Account(
        internalId: 'acc_600654321',
        uid: '600654321',
        server: 'America',
        label: 'UID 600******21 (America)',
        createdAt: DateTime.now(),
        lastUsedAt: DateTime.now(),
      );
      await accountRepo.createAccount(account);
      await accountRepo.setActiveAccount(account.internalId);

      // Pre-populate SQLite with 1,184 historical wishes
      final historicalWishes = List.generate(
        1184,
        (i) => Wish(
          id: 'hist_wish_$i',
          accountId: account.internalId,
          externalWishId: 'hist_ext_$i',
          time: DateTime.utc(2023, 1, 1).add(Duration(hours: i)),
          itemName: i % 80 == 0 ? 'Mona' : 'Sharpshooter',
          itemType: i % 80 == 0 ? WishItemType.character : WishItemType.weapon,
          rarity: i % 80 == 0 ? 5 : 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: (i % 80) + 1,
          createdAt: DateTime.now(),
        ),
      );

      await wishRepo.insertMany(historicalWishes);
      expect(await wishRepo.getWishCount(accountId: account.internalId), 1184);

      // Remote endpoint now returns only a sliding window of 500 wishes
      final remoteWindow500 = List.generate(
        500,
        (i) => makeRawWish(
          id: 'remote_ext_$i',
          gachaType: '301',
          name: 'Recent Weapon',
          itemType: 'Weapon',
          rankType: 3,
          time: '2026-03-01 10:00:00',
        ),
      );

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {'list': remoteWindow500},
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['301'],
      );
      expect(res.inserted, 500);

      // SQLite must contain all 1,184 historical pulls + 500 newly imported = 1,684 pulls
      final totalInDb = await wishRepo.getWishCount(
        accountId: account.internalId,
      );
      expect(totalInDb, 1184 + 500);

      // Verify oldest historical pull still exists
      final oldest = (await wishRepo.getWishes(
        accountId: account.internalId,
        limit: 10,
        offset: 1674,
      )).first;
      expect(oldest.id.contains('hist_wish'), isTrue);
    });

    // =========================================================================
    // Scenario 7: Unknown Gacha Type Handling
    // =========================================================================
    test('Requirement 7: Unknown gacha type 999 is imported into SQLite and preserved', () async {
      final unknownWish = makeRawWish(
        id: 'future_gacha_01',
        gachaType: '999',
        name: 'Future Item',
        itemType: 'Character',
        rankType: 5,
        time: '2027-01-01 12:00:00',
      );

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {
                'list': [unknownWish],
              },
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      final res = await importer.execute(
        injectedAuthContext: testAuthContext,
        bannerCodes: ['999'],
      );
      expect(res.inserted, 1);

      final active = await accountRepo.getActiveAccount();
      final wishes = await wishRepo.getWishes(accountId: active!.internalId);
      expect(wishes.length, 1);
      expect(
        wishes.first.gachaType,
        '999',
        reason: 'Raw unknown gacha_type must be preserved',
      );
      expect(wishes.first.itemName, 'Future Item');
    });

    // =========================================================================
    // Scenario 3: Zero Persistence Security Audit
    // =========================================================================
    test('Requirement 3: Strict Zero Persistence of Authkey and Credentials in all SQLite tables', () async {
      final rawWish = makeRawWish(
        id: 'sec_test_01',
        gachaType: '301',
        name: 'Security Check Pull',
        itemType: 'Weapon',
        rankType: 3,
        time: '2026-03-01 12:00:00',
      );

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        if (endId == '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'data': {
                'list': [rawWish],
              },
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'data': {'list': []},
          }),
          200,
        );
      });

      const sensitiveAuthkey = 'SUPER_SENSITIVE_AUTHKEY_DO_NOT_PERSIST_998877';
      final authContext = WishAuthContext(
        apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
        authkey: sensitiveAuthkey,
        additionalParams: {
          'auth_appid': 'webview_gacha',
          'game_version': 'OSRELWin5.4.0',
        },
      );

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        ),
      );

      await importer.execute(
        injectedAuthContext: authContext,
        bannerCodes: ['301'],
      );

      // Inspect ALL user tables in SQLite
      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';",
          )
          .get();
      expect(tableRows.isNotEmpty, isTrue);

      final forbiddenSubstrings = [
        sensitiveAuthkey,
        'SUPER_SENSITIVE_AUTHKEY',
        'auth_appid=webview_gacha',
        'authkey=',
        'authkey_ver=',
      ];

      for (final t in tableRows) {
        final tableName = t.read<String>('name');
        final rows = await db.customSelect('SELECT * FROM $tableName;').get();
        for (final row in rows) {
          final rowContent = row.data.toString();
          for (final forbidden in forbiddenSubstrings) {
            expect(
              rowContent.contains(forbidden),
              isFalse,
              reason:
                  'Forbidden credential "$forbidden" found in SQLite table "$tableName": $rowContent',
            );
          }
        }
      }

      // 1. Check import_sessions table specifically
      final sessions = await db.importSessionDao.getSessionsForAccount(
        'acc_genshin_600654321',
      );
      expect(sessions.isNotEmpty, isTrue);
      for (final s in sessions) {
        expect(s.id.contains('authkey'), isFalse);
        expect(s.id.contains(sensitiveAuthkey), isFalse);
        expect(s.source, 'automatic');
      }

      // 2. Check settings table explicitly
      final settings = await db.settingsDao.getSettings();
      if (settings != null) {
        final settingsStr = settings.toString();
        for (final forbidden in forbiddenSubstrings) {
          expect(
            settingsStr.contains(forbidden),
            isFalse,
            reason:
                'Forbidden credential "$forbidden" leaked into Settings: $settingsStr',
          );
        }
      }

      // 3. Check backup metadata & backup JSON export explicitly
      final backupRepo = DriftBackupRepository(db);
      final snapshot = await backupRepo.createSnapshot(
        type: BackupType.beforeImport,
      );
      expect(snapshot.note?.contains('authkey') ?? false, isFalse);
      expect(snapshot.note?.contains(sensitiveAuthkey) ?? false, isFalse);

      final exportedJson = await backupRepo.exportBackupJson();
      for (final forbidden in forbiddenSubstrings) {
        expect(
          exportedJson.contains(forbidden),
          isFalse,
          reason:
              'Forbidden credential "$forbidden" leaked into exported backup JSON',
        );
      }

      // 4. Check application logs directory if logs exist
      final logsDir = await AppPaths.logsDirectory;
      if (await logsDir.exists()) {
        final logFiles = logsDir.listSync().whereType<File>();
        for (final file in logFiles) {
          final content = await file.readAsString();
          for (final forbidden in forbiddenSubstrings) {
            expect(
              content.contains(forbidden),
              isFalse,
              reason:
                  'Forbidden credential "$forbidden" found in application log file "${file.path}"',
            );
          }
        }
      }
    });
  });
}
