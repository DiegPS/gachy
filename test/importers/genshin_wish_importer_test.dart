import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/importers/genshin/gacha_log_client.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/data/repositories/drift/drift_backup_repository.dart';
import 'package:gachy/data/repositories/drift/drift_wish_repository.dart';
import 'package:gachy/domain/models/account.dart';
import 'package:gachy/domain/models/backup_record.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/cancellation_token.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/models/wish_auth_context.dart';
import 'package:gachy/domain/services/genshin_wish_importer.dart';

void main() {
  group('GenshinWishImporter End-to-End Tests', () {
    late AppDatabase db;
    late DriftAccountRepository accountRepo;
    late DriftWishRepository wishRepo;

    setUp(() {
      db = AppDatabase.forTesting();
      accountRepo = DriftAccountRepository(db);
      wishRepo = DriftWishRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'Full end-to-end import pipeline with mock client and in-memory Drift',
      () async {
        // Mock API returning 2 pages for 301, empty for others
        final mockClient = MockClient((request) async {
          final uri = request.url;
          final gachaType = uri.queryParameters['gacha_type'];
          final endId = uri.queryParameters['end_id'] ?? '0';

          if (gachaType == '301') {
            if (endId == '0') {
              // Page 1
              return http.Response(
                json.encode({
                  'retcode': 0,
                  'message': 'OK',
                  'data': {
                    'page': '1',
                    'size': '20',
                    'list': [
                      {
                        'uid': '600555777',
                        'gacha_type': '301',
                        'time': '2026-03-02 14:00:00',
                        'name': 'Columbina',
                        'item_type': 'Character',
                        'rank_type': '5',
                        'id': '2000000000000000002',
                      },
                      {
                        'uid': '600555777',
                        'gacha_type': '301',
                        'time': '2026-03-02 13:59:00',
                        'name': 'Rust',
                        'item_type': 'Weapon',
                        'rank_type': '4',
                        'id': '2000000000000000001',
                      },
                    ],
                  },
                }),
                200,
              );
            } else if (endId == '2000000000000000001') {
              // Page 2
              return http.Response(
                json.encode({
                  'retcode': 0,
                  'message': 'OK',
                  'data': {
                    'page': '2',
                    'size': '20',
                    'list': [
                      {
                        'uid': '600555777',
                        'gacha_type': '301',
                        'time': '2026-03-01 10:00:00',
                        'name': 'Cool Steel',
                        'item_type': 'Weapon',
                        'rank_type': '3',
                        'id': '1999999999999999999',
                      },
                    ],
                  },
                }),
                200,
              );
            }
          }

          // Empty for all other pages/banners
          return http.Response(
            json.encode({
              'retcode': 0,
              'message': 'OK',
              'data': {'page': '1', 'size': '20', 'list': []},
            }),
            200,
          );
        });

        final gachaClient = GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        );

        final importer = GenshinWishImporter(
          accountRepository: accountRepo,
          wishRepository: wishRepo,
          database: db,
          gachaClient: gachaClient,
          backupRepository: DriftBackupRepository(db),
        );

        final authContext = WishAuthContext(
          apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
          authkey: 'TEMPORARY_SESSION_KEY_DO_NOT_PERSIST',
          gameBiz: 'hk4e_global',
        );

        // 1. First import run
        final result1 = await importer.execute(
          injectedAuthContext: authContext,
          bannerCodes: ['301', '302', '200'],
        );

        expect(result1.detected, 3);
        expect(result1.inserted, 3);
        expect(result1.duplicates, 0);
        expect(result1.postImportBackupVerified, isTrue);
        expect(result1.backupWarning, isNull);
        final confirmedBackups =
            (await DriftBackupRepository(db).getSnapshots())
                .where((snapshot) => snapshot.type == BackupType.afterImport)
                .toList();
        expect(confirmedBackups, hasLength(1));
        expect(confirmedBackups.single.accountsCount, 1);
        expect(confirmedBackups.single.wishesCount, 3);

        // Verify Account was created with correct America server from UID prefix 6
        final activeAccount = await accountRepo.getActiveAccount();
        expect(activeAccount, isNotNull);
        expect(activeAccount!.uid, '600555777');
        expect(activeAccount.server, 'America');

        // Verify wishes exist in database
        final dbWishes = await wishRepo.getWishes(
          accountId: activeAccount.internalId,
        );
        expect(dbWishes.length, 3);
        expect(
          dbWishes.any((w) => w.itemName == 'Columbina' && w.rarity == 5),
          isTrue,
        );
        expect(
          dbWishes.any((w) => w.itemName == 'Rust' && w.rarity == 4),
          isTrue,
        );
        expect(
          dbWishes.any((w) => w.itemName == 'Cool Steel' && w.rarity == 3),
          isTrue,
        );

        // Verify authkey is NOT in the database anywhere
        final allWishesRaw = await db.wishDao.getAllWishesAscending(
          activeAccount.internalId,
        );
        for (final w in allWishesRaw) {
          expect(w.id.contains('TEMPORARY_SESSION_KEY'), isFalse);
          expect(w.itemName.contains('TEMPORARY_SESSION_KEY'), isFalse);
        }

        // Simulate a user upgrading from the first internal schema 9 build:
        // the manifest exists but the checkpoint write failed before the gap
        // columns were available. The importer must recover fast evidence from
        // the completed session instead of traversing every historical page.
        await db.customStatement('DELETE FROM wish_sync_checkpoints');

        // 2. Second import run (verify checkpoint recovery, deduplication, and
        // early stopping)
        final result2 = await importer.execute(
          injectedAuthContext: authContext,
          bannerCodes: ['301', '302', '200'],
          fullRescan: false,
        );

        expect(result2.inserted, 0);
        expect(result2.duplicates, greaterThanOrEqualTo(2));
        expect(result2.incrementalBanners, 1);
        expect(result2.pagesFetched, lessThan(result1.pagesFetched));
        expect(
          result2.pagesFetched,
          4,
          reason: 'Two tiny character pages are needed to prove all 3 known IDs; the other categories need one page each',
        );
        expect(
          (await DriftBackupRepository(db).getSnapshots()).where(
            (snapshot) => snapshot.type != BackupType.manual,
          ),
          hasLength(1),
          reason: 'An up-to-date sync must not create another backup',
        );

        // Wishes count remains 3 (no duplicates inserted)
        final dbWishesAfter = await wishRepo.getWishes(
          accountId: activeAccount.internalId,
        );
        expect(dbWishesAfter.length, 3);

        // 3. A locally missing wish invalidates the manifest and forces a
        // complete remote repair instead of trusting the fast checkpoint.
        await wishRepo.deleteWish(
          'pull_genshin_${activeAccount.internalId}_1999999999999999999',
        );
        final repaired = await importer.execute(
          injectedAuthContext: authContext,
          bannerCodes: ['301', '302', '200'],
        );
        expect(repaired.inserted, 1);
        expect(repaired.fullScanBanners, 3);
        expect(repaired.unresolvedHistoricalGaps, 0);
        expect(
          await wishRepo.getWishCount(accountId: activeAccount.internalId),
          3,
        );
        final automaticAfterRepair =
            (await DriftBackupRepository(db).getSnapshots()).where(
              (snapshot) => snapshot.type != BackupType.manual,
            );
        expect(automaticAfterRepair, hasLength(2));
        expect(automaticAfterRepair.first.wishesCount, 3);

        // 3. Existing historical manual wishes are NOT deleted or overwritten
        final manualWish = Wish(
          id: 'manual_wish_archive_1',
          accountId: activeAccount.internalId,
          time: DateTime.utc(2025, 1, 1),
          itemName: 'Favonius Lance',
          itemType: WishItemType.weapon,
          rarity: 4,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.manual,
          pity: 1,
          createdAt: DateTime.utc(2025, 1, 1),
        );
        await wishRepo.insertWish(manualWish);

        // Re-run import
        final result3 = await importer.execute(
          injectedAuthContext: authContext,
          bannerCodes: ['301'],
        );

        expect(result3.inserted, 0);
        final finalWishes = await wishRepo.getWishes(
          accountId: activeAccount.internalId,
        );
        expect(finalWishes.length, 4);
        expect(finalWishes.any((w) => w.id == 'manual_wish_archive_1'), isTrue);
      },
    );

    test('default sync queries the shared character history only once', () {
      expect(GenshinWishImporter.defaultBanners, contains('301'));
      expect(GenshinWishImporter.defaultBanners, isNot(contains('400')));
    });

    test(
      'falls back from an expired cached authkey to a valid candidate',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'wish_auth_candidates_',
        );
        addTearDown(() => directory.delete(recursive: true));
        final cache = File('${directory.path}${Platform.pathSeparator}data_2');
        await cache.writeAsString(
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=VALID_KEY&timestamp=1000&lang=en&game_biz=hk4e_global\x00'
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=EXPIRED_KEY&timestamp=2000&lang=en&game_biz=hk4e_global\x00',
        );
        final attemptedKeys = <String>[];
        final mockClient = MockClient((request) async {
          final key = request.url.queryParameters['authkey']!;
          attemptedKeys.add(key);
          if (key == 'EXPIRED_KEY') {
            return http.Response(
              json.encode({'retcode': -101, 'message': 'authkey timeout'}),
              200,
            );
          }
          if (request.url.queryParameters['end_id'] != '0') {
            return http.Response(
              json.encode({
                'retcode': 0,
                'message': 'OK',
                'data': {'list': <Object>[]},
              }),
              200,
            );
          }
          return http.Response(
            json.encode({
              'retcode': 0,
              'message': 'OK',
              'data': {
                'list': [
                  {
                    'uid': '600555777',
                    'gacha_type': '301',
                    'time': '2026-03-02 14:00:00',
                    'name': 'Slingshot',
                    'item_type': 'Weapon',
                    'rank_type': '3',
                    'id': '2000000000000000099',
                  },
                ],
              },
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

        final result = await importer.execute(
          overrideData2Path: cache.path,
          bannerCodes: const ['301'],
        );

        expect(attemptedKeys.take(2), ['EXPIRED_KEY', 'VALID_KEY']);
        expect(result.inserted, 1);
        expect(result.account?.uid, '600555777');
      },
    );

    test('prefers the selected account when cache contains multiple valid accounts', () async {
      final now = DateTime.utc(2026, 9, 9);
      const preferredUid = '600123456';
      const otherUid = '612340072';
      await accountRepo.createAccount(
        Account(
          internalId: 'acc_$preferredUid',
          uid: preferredUid,
          server: 'America',
          label: 'Preferred',
          createdAt: now,
          lastUsedAt: now,
        ),
      );
      await accountRepo.createAccount(
        Account(
          internalId: 'acc_$otherUid',
          uid: otherUid,
          server: 'America',
          label: 'Other',
          createdAt: now,
          lastUsedAt: now,
        ),
      );
      await accountRepo.setActiveAccount('acc_$preferredUid');

      final directory = await Directory.systemTemp.createTemp(
        'wish_multi_account_candidates_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final cache = File('${directory.path}${Platform.pathSeparator}data_2');
      await cache.writeAsString(
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=PREFERRED_KEY&timestamp=1000&lang=en&game_biz=hk4e_global\x00'
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=OTHER_KEY&timestamp=2000&lang=en&game_biz=hk4e_global\x00',
      );
      final attemptedKeys = <String>[];
      final mockClient = MockClient((request) async {
        final key = request.url.queryParameters['authkey']!;
        attemptedKeys.add(key);
        if (request.url.queryParameters['end_id'] != '0') {
          return http.Response(
            json.encode({
              'retcode': 0,
              'message': 'OK',
              'data': {'list': <Object>[]},
            }),
            200,
          );
        }
        final uid = key == 'PREFERRED_KEY' ? preferredUid : otherUid;
        return http.Response(
          json.encode({
            'retcode': 0,
            'message': 'OK',
            'data': {
              'list': [
                {
                  'uid': uid,
                  'gacha_type': '301',
                  'time': '2026-09-09 08:00:00',
                  'name': 'Slingshot',
                  'item_type': 'Weapon',
                  'rank_type': '3',
                  'id': key == 'PREFERRED_KEY' ? '9000002' : '9000001',
                },
              ],
            },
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

      final result = await importer.execute(
        overrideData2Path: cache.path,
        bannerCodes: const ['301'],
        preferredAccountUid: preferredUid,
      );

      expect(attemptedKeys.take(2), ['OTHER_KEY', 'PREFERRED_KEY']);
      expect(result.account?.uid, preferredUid);
      expect(result.synchronizedDifferentAccount, isFalse);
      expect(result.bannerInserted, {'301': 1});
      expect(result.bannerPagesFetched, {'301': 2});
      expect((await accountRepo.getActiveAccount())?.uid, preferredUid);

      // The credential itself is never persisted. Only its one-way fingerprint
      // is associated with the UID so subsequent launches can try the selected
      // account first instead of probing every cached account.
      final fingerprints = await db.wishAuthBindingDao.fingerprintsForUid(
        preferredUid,
      );
      expect(fingerprints, hasLength(1));
      expect(fingerprints.single, isNot(contains('PREFERRED_KEY')));

      attemptedKeys.clear();
      await importer.execute(
        overrideData2Path: cache.path,
        bannerCodes: const ['301'],
        preferredAccountUid: preferredUid,
      );
      expect(attemptedKeys.first, 'PREFERRED_KEY');
    });

    test(
      'add-account import uses the newest valid cache account and selects it',
      () async {
        final now = DateTime.utc(2026, 9, 9);
        await accountRepo.createAccount(
          Account(
            internalId: 'acc_600123456',
            uid: '600123456',
            server: 'America',
            label: 'Existing',
            createdAt: now,
            lastUsedAt: now,
          ),
        );
        await accountRepo.setActiveAccount('acc_600123456');

        final directory = await Directory.systemTemp.createTemp(
          'wish_add_account_candidates_',
        );
        addTearDown(() => directory.delete(recursive: true));
        final cache = File('${directory.path}${Platform.pathSeparator}data_2');
        await cache.writeAsString(
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=OLD_KEY&timestamp=1000&lang=en&game_biz=hk4e_global\x00'
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=NEW_KEY&timestamp=2000&lang=en&game_biz=hk4e_global\x00',
        );
        final attemptedKeys = <String>[];
        final mockClient = MockClient((request) async {
          final key = request.url.queryParameters['authkey']!;
          attemptedKeys.add(key);
          final isFirstPage = request.url.queryParameters['end_id'] == '0';
          final uid = key == 'NEW_KEY' ? '612340072' : '600123456';
          return http.Response(
            json.encode({
              'retcode': 0,
              'message': 'OK',
              'data': {
                'list': isFirstPage
                    ? [
                        {
                          'uid': uid,
                          'gacha_type': '301',
                          'time': '2026-09-09 08:00:00',
                          'name': 'Slingshot',
                          'item_type': 'Weapon',
                          'rank_type': '3',
                          'id': key == 'NEW_KEY' ? '9100002' : '9100001',
                        },
                      ]
                    : <Object>[],
              },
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

        final result = await importer.execute(
          overrideData2Path: cache.path,
          bannerCodes: const ['301'],
          useNewestCacheAccount: true,
          activateResolvedAccount: true,
        );

        expect(attemptedKeys.first, 'NEW_KEY');
        expect(result.account?.uid, '612340072');
        expect((await accountRepo.getActiveAccount())?.uid, '612340072');
        expect(await accountRepo.getAllAccounts(), hasLength(2));
      },
    );

    test(
      'never creates a fictitious account when the API cannot reveal a UID',
      () async {
        final mockClient = MockClient(
          (request) async => http.Response(
            json.encode({
              'retcode': 0,
              'message': 'OK',
              'data': {'list': <Object>[]},
            }),
            200,
          ),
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

        await expectLater(
          importer.execute(
            injectedAuthContext: WishAuthContext(
              apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
              authkey: 'VALID_BUT_EMPTY',
              authkeyVer: '1',
              signType: '2',
              gameBiz: 'hk4e_global',
              lang: 'en',
            ),
            bannerCodes: const ['301'],
          ),
          throwsA(isA<AccountIdentityUnavailableException>()),
        );
        expect(await accountRepo.getAllAccounts(), isEmpty);
      },
    );

    test(
      'selected-account sync refuses to write another detected UID',
      () async {
        final now = DateTime.utc(2026, 9, 9);
        await accountRepo.createAccount(
          Account(
            internalId: 'selected',
            uid: '600123456',
            server: 'America',
            label: 'Selected',
            createdAt: now,
            lastUsedAt: now,
          ),
        );
        await accountRepo.setActiveAccount('selected');
        final mockClient = MockClient(
          (request) async => http.Response(
            json.encode({
              'retcode': 0,
              'message': 'OK',
              'data': {
                'list': [
                  {
                    'uid': '612340072',
                    'gacha_type': '301',
                    'time': '2026-09-09 08:00:00',
                    'name': 'Slingshot',
                    'item_type': 'Weapon',
                    'rank_type': '3',
                    'id': '9200001',
                  },
                ],
              },
            }),
            200,
          ),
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

        await expectLater(
          importer.execute(
            injectedAuthContext: WishAuthContext(
              apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
              authkey: 'OTHER_ACCOUNT',
            ),
            bannerCodes: const ['301'],
            preferredAccountUid: '600123456',
          ),
          throwsA(isA<SelectedAccountUnavailableException>()),
        );
        expect(await accountRepo.getAllAccounts(), hasLength(1));
        expect(await wishRepo.getWishCount(accountId: 'selected'), 0);
      },
    );

    test('Cancelling import via CancellationToken aborts gracefully before DB insert and updates session to cancelled', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          json.encode({
            'retcode': 0,
            'message': 'OK',
            'data': {
              'page': '1',
              'size': '20',
              'list': [
                {
                  'uid': '600111222',
                  'gacha_type': '301',
                  'time': '2026-03-02 14:00:00',
                  'name': 'Columbina',
                  'item_type': 'Character',
                  'rank_type': '5',
                  'id': '3000000000000000001',
                },
              ],
            },
          }),
          200,
        );
      });

      final gachaClient = GachaLogClient(
        httpClient: mockClient,
        requestDelay: Duration.zero,
      );

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: gachaClient,
      );

      final authContext = WishAuthContext(
        apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
        authkey: 'CANCEL_TEST_KEY',
        gameBiz: 'hk4e_global',
      );

      final cancellationToken = CancellationToken();

      // Trigger cancellation when downloading stage starts
      final future = importer.execute(
        injectedAuthContext: authContext,
        bannerCodes: ['301'],
        cancellationToken: cancellationToken,
        onProgress: (progress) {
          if (progress.stage == 'downloading') {
            cancellationToken.cancel();
          }
        },
      );

      await expectLater(future, throwsA(isA<ImportCancelledException>()));

      // Verify no wishes were inserted into database
      final wishes = await wishRepo.getWishes(
        accountId: 'acc_genshin_600111222',
      );
      expect(wishes.isEmpty, isTrue);

      // Verify import session was marked cancelled in SQLite
      final sessions = await (db.select(db.importSessionsTable)).get();
      expect(sessions.any((s) => s.status == 'cancelled'), isTrue);
    });

    test('Preserves typed AuthkeyExpiredException when HoYoverse returns retcode -101', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          json.encode({
            'retcode': -101,
            'message': 'authkey timeout',
            'data': null,
          }),
          200,
        );
      });

      final gachaClient = GachaLogClient(
        httpClient: mockClient,
        requestDelay: Duration.zero,
      );

      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: gachaClient,
      );

      final authContext = WishAuthContext(
        apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
        authkey: 'EXPIRED_KEY',
        gameBiz: 'hk4e_global',
      );

      expect(
        () => importer.execute(
          injectedAuthContext: authContext,
          bannerCodes: ['301'],
        ),
        throwsA(isA<AuthkeyExpiredException>()),
      );
    });

    test('Mainland China import repairs account region and stores API time as UTC+8', () async {
      const testUid = '123456789';
      final incorrectlyClassifiedAccount = Account(
        internalId: 'acc_$testUid',
        uid: testUid,
        server: 'America',
        label: 'UID $testUid (America)',
        createdAt: DateTime.utc(2026, 1, 1),
        lastUsedAt: DateTime.utc(2026, 1, 1),
      );
      await accountRepo.createAccount(incorrectlyClassifiedAccount);

      final mockClient = MockClient((request) async {
        final endId = request.url.queryParameters['end_id'] ?? '0';
        final list = endId == '0'
            ? [
                {
                  'uid': testUid,
                  'gacha_type': '301',
                  'time': '2026-03-02 14:00:00',
                  'name': 'Cool Steel',
                  'item_type': 'Weapon',
                  'rank_type': '3',
                  'id': '2100000000000000001',
                },
              ]
            : <Map<String, dynamic>>[];
        return http.Response(
          json.encode({
            'retcode': 0,
            'message': 'OK',
            'data': {'list': list},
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
      final authContext = WishAuthContext(
        apiBaseUrl: 'https://public-operation-hk4e.mihoyo.com/gacha_info/api/getGachaLog',
        authkey: 'CHINA_SESSION_KEY',
        gameBiz: 'hk4e_cn',
        lang: 'zh-cn',
        additionalParams: const {'region': 'cn_gf01'},
      );

      final result = await importer.execute(
        injectedAuthContext: authContext,
        bannerCodes: ['301'],
      );

      expect(result.inserted, 1);
      final repairedAccount = await accountRepo.getAccountByUid(testUid);
      expect(repairedAccount!.server, 'China (Official)');
      expect(
        repairedAccount.label,
        'UID $testUid (China (Official))',
        reason: 'Only the generated label should follow the repaired region',
      );
      final wishes = await wishRepo.getWishes(
        accountId: repairedAccount.internalId,
      );
      expect(wishes.single.time, DateTime.utc(2026, 3, 2, 6));
    });

    test('Regression: existing account with UID X + 1,184 wishes does not duplicate on re-import', () async {
      // 1. Pre-seed account with UID 600999888 and 1,184 existing wishes
      const testUid = '600999888';
      final initialAccount = Account(
        internalId: 'acc_$testUid',
        uid: testUid,
        server: 'America',
        label: 'UID $testUid (America)',
        createdAt: DateTime.utc(2026, 1, 1),
        lastUsedAt: DateTime.utc(2026, 1, 1),
      );
      await accountRepo.createAccount(initialAccount);

      final historicalWishes = List.generate(
        1184,
        (i) => Wish(
          id: 'hist_$i',
          accountId: initialAccount.internalId,
          externalWishId: '170000000000000${i.toString().padLeft(4, '0')}',
          time: DateTime.utc(2025, 1, 1).add(Duration(minutes: i)),
          itemName: i % 2 == 0 ? 'Debate Club' : 'Cool Steel',
          itemType: WishItemType.weapon,
          rarity: 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: (i % 80) + 1,
          createdAt: DateTime.utc(2025, 1, 1),
        ),
      );
      await wishRepo.insertMany(historicalWishes);

      // Verify pre-condition: 1 account, 1,184 wishes
      expect((await accountRepo.getAllAccounts()).length, 1);
      expect(
        await wishRepo.getWishCount(accountId: initialAccount.internalId),
        1184,
      );

      // 2. Mock HoYoverse endpoint returning:
      // - 2 brand new wishes + 18 overlapping duplicate wishes
      final mockClient = MockClient((request) async {
        final uri = request.url;
        final gachaType = uri.queryParameters['gacha_type'];
        final endId = uri.queryParameters['end_id'] ?? '0';

        if (gachaType == '301') {
          if (endId == '0') {
            final list = <Map<String, dynamic>>[
              {
                'uid': ' $testUid ', // whitespace tested
                'gacha_type': '301',
                'time': '2026-09-01 12:00:00',
                'name': 'New Character Pull 1',
                'item_type': 'Character',
                'rank_type': '5',
                'id': '1799999999999990001',
              },
              {
                'uid': testUid,
                'gacha_type': '301',
                'time': '2026-09-01 11:59:00',
                'name': 'New Weapon Pull 2',
                'item_type': 'Weapon',
                'rank_type': '4',
                'id': '1799999999999990002',
              },
              ...List.generate(
                18,
                (i) => {
                  'uid': testUid,
                  'gacha_type': '301',
                  'time': '2025-01-01 00:00:00',
                  'name': i % 2 == 0 ? 'Debate Club' : 'Cool Steel',
                  'item_type': 'Weapon',
                  'rank_type': '3',
                  'id': historicalWishes[i].externalWishId,
                },
              ),
            ];
            return http.Response(
              json.encode({
                'retcode': 0,
                'message': 'OK',
                'data': {'list': list},
              }),
              200,
            );
          } else {
            return http.Response(
              json.encode({
                'retcode': 0,
                'message': 'OK',
                'data': {'list': []},
              }),
              200,
            );
          }
        }
        return http.Response(
          json.encode({
            'retcode': 0,
            'message': 'OK',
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

      final authContext = WishAuthContext(
        apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
        authkey: 'VALID_AUTHKEY',
        gameBiz: 'hk4e_global',
      );

      final result = await importer.execute(
        injectedAuthContext: authContext,
        bannerCodes: ['301'],
      );

      // 3. Assertions:
      // - Account count must remain exactly 1 (no duplicate account created)
      final allAccounts = await accountRepo.getAllAccounts();
      expect(
        allAccounts.length,
        1,
        reason: 'Must NOT create a duplicate account for the same UID',
      );
      expect(allAccounts.first.internalId, initialAccount.internalId);

      // - Only genuinely new wishes inserted (2 new, 18 duplicates)
      expect(result.inserted, 2);
      expect(result.duplicates, 18);

      // - Total wishes in SQLite is exactly 1184 + 2 = 1186
      final finalWishCount = await wishRepo.getWishCount(
        accountId: initialAccount.internalId,
      );
      expect(finalWishCount, 1186);
    });
  });
}
