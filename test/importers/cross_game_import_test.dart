import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/importers/genshin/gacha_log_client.dart';
import 'package:gachy/data/importers/genshin/gacha_response_mapper.dart';
import 'package:gachy/data/importers/genshin/wish_url_extractor.dart';
import 'package:gachy/data/importers/hoyo/hoyo_log_parser.dart';
import 'package:gachy/data/importers/uigf/service/uigf_transfer_service.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/data/repositories/drift/drift_wish_repository.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/games/hoyo_game_profile.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish_auth_context.dart';
import 'package:gachy/domain/services/genshin_wish_importer.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HoYoverse cross-game client adapters', () {
    test('parses Star Rail and ZZZ Player.log path formats', () {
      final hsr = HoyoLogParser.parseLogContent(
        r'Loading player data from D:/Games/Star Rail/Game/StarRail_Data/data.unity3d',
        profile: HoyoGameProfile.starRail,
        checkExists: false,
      );
      final zzz = HoyoLogParser.parseLogContent(
        r'[Subsystems] Discovering subsystems at path E:/Games/ZenlessZoneZero/ZenlessZoneZero_Data/UnitySubsystems',
        profile: HoyoGameProfile.zenless,
        checkExists: false,
      );

      expect(hsr?.gameDataDir, contains(r'StarRail_Data'));
      expect(hsr?.gameDataDir, isNot(contains('data.unity3d')));
      expect(hsr?.gameDir, isNot(contains('StarRail_Data')));
      expect(zzz?.gameDataDir, contains('ZenlessZoneZero_Data'));
      expect(zzz?.gameDataDir, isNot(contains('UnitySubsystems')));
      expect(zzz?.gameDir, isNot(contains('ZenlessZoneZero_Data')));
    });

    test('extracts only the endpoint allowlisted for the selected game', () {
      const hsrUrl =
          'https://public-operation-hkrpg-sg.hoyoverse.com/common/gacha_record/api/getLdGachaLog?authkey=SAFE_KEY&game_biz=hkrpg_global&lang=en-us';
      final hsr = WishUrlExtractor.extractFromBytes(
        Uint8List.fromList(latin1.encode(hsrUrl)),
        profile: HoyoGameProfile.starRail,
      );
      expect(hsr.apiBaseUrl, endsWith('/getLdGachaLog'));
      expect(hsr.gameBiz, 'hkrpg_global');

      expect(
        () => WishUrlExtractor.extractFromBytes(
          Uint8List.fromList(latin1.encode(hsrUrl)),
          profile: HoyoGameProfile.zenless,
        ),
        throwsA(isA<WishUrlNotFoundException>()),
      );
    });

    test('preserves game-specific protocol parameters in API requests', () {
      final context = WishAuthContext(
        apiBaseUrl: 'https://public-operation-nap-sg.hoyoverse.com/common/gacha_record/api/getGachaLog',
        authkey: 'safe',
        gameBiz: 'nap_global',
        additionalParams: const {
          'authkey': 'old',
          'game_biz': 'nap_global',
          'region': 'prod_gf_us',
          'region_short': 'us',
          'plat_type': 'pc',
          'size': '5',
        },
      );

      final uri = context.buildGachaUri(gachaType: '2', endId: '123');

      expect(uri.queryParameters['region'], 'prod_gf_us');
      expect(uri.queryParameters['region_short'], 'us');
      expect(uri.queryParameters['plat_type'], 'pc');
      expect(uri.queryParameters['size'], '20');
      expect(uri.queryParameters['end_id'], '123');
      expect(uri.queryParameters['authkey'], 'safe');
    });

    test('maps identical pool codes using each game policy', () {
      Map<String, dynamic> raw(String type) => {
        'id': '123',
        'gacha_type': type,
        'gacha_id': 'pool-1',
        'rank_type': '5',
        'time': '2026-01-01 00:00:00',
        'name': 'Test item',
        'item_id': '1001',
        'item_type': 'Character',
      };

      final hsr = GachaResponseMapper.mapRawItemToWish(
        raw: raw('2'),
        accountInternalId: 'acc_star_rail_1',
        importSessionId: 's1',
        profile: HoyoGameProfile.starRail,
      );
      final zzz = GachaResponseMapper.mapRawItemToWish(
        raw: {...raw('2'), 'rank_type': '4'},
        accountInternalId: 'acc_zenless_1',
        importSessionId: 's2',
        profile: HoyoGameProfile.zenless,
      );

      expect(hsr.gameId, GameId.honkaiStarRail);
      expect(hsr.bannerType, BannerType.hsrDeparture);
      expect(zzz.gameId, GameId.zenlessZoneZero);
      expect(zzz.bannerType, BannerType.zzzExclusive);
      expect(zzz.rarity, 5, reason: 'ZZZ API rank 4 is an S-rank pull');
      expect(hsr.id, isNot(zzz.id));
    });

    test(
      'Star Rail automatic import persists a namespaced account and pulls',
      () async {
        final database = AppDatabase.forTesting();
        addTearDown(database.close);
        final accounts = DriftAccountRepository(database);
        final wishes = DriftWishRepository(database);
        final client = GachaLogClient(
          requestDelay: Duration.zero,
          httpClient: MockClient((request) async {
            final endId = request.url.queryParameters['end_id'];
            final list = endId == '0'
                ? [
                    {
                      'uid': '800000001',
                      'gacha_type': '11',
                      'gacha_id': '2003',
                      'item_id': '10000000',
                      'time': '2026-01-01 00:00:00',
                      'name': 'Test Character',
                      'item_type': 'Character',
                      'rank_type': '5',
                      'id': '1800000000000000001',
                    },
                  ]
                : <Map<String, dynamic>>[];
            return http.Response(
              jsonEncode({
                'retcode': 0,
                'message': 'OK',
                'data': {'list': list},
              }),
              200,
            );
          }),
        );
        final importer = GenshinWishImporter(
          accountRepository: accounts,
          wishRepository: wishes,
          database: database,
          gachaClient: client,
          profile: HoyoGameProfile.starRail,
        );

        final result = await importer.execute(
          injectedAuthContext: WishAuthContext(
            apiBaseUrl: 'https://public-operation-hkrpg-sg.hoyoverse.com/common/gacha_record/api/getGachaLog',
            authkey: 'test',
            gameBiz: 'hkrpg_global',
          ),
          bannerCodes: const ['11'],
        );

        expect(result.inserted, 1);
        final account = await accounts.getAccountByUid(
          '800000001',
          gameId: GameId.honkaiStarRail,
        );
        expect(account, isNotNull);
        final stored = await wishes.getWishes(accountId: account!.internalId);
        expect(stored.single.gameId, GameId.honkaiStarRail);
        expect(stored.single.bannerType, BannerType.hsrCharacterEvent);
        expect(stored.single.bannerId, '2003');
        expect(stored.single.pity, 1);
      },
    );

    test('Zenless automatic import normalizes S-rank records', () async {
      final database = AppDatabase.forTesting();
      addTearDown(database.close);
      final accounts = DriftAccountRepository(database);
      final wishes = DriftWishRepository(database);
      final client = GachaLogClient(
        requestDelay: Duration.zero,
        httpClient: MockClient((request) async {
          final list = request.url.queryParameters['end_id'] == '0'
              ? [
                  {
                    'uid': '100000001',
                    'gacha_type': '2',
                    'item_id': '2001',
                    'time': '2026-01-01 00:00:00',
                    'name': 'Test Agent',
                    'item_type': 'Agent',
                    'rank_type': '4',
                    'id': '1800000000000000002',
                  },
                ]
              : <Map<String, dynamic>>[];
          return http.Response(
            jsonEncode({
              'retcode': 0,
              'message': 'OK',
              'data': {'list': list},
            }),
            200,
          );
        }),
      );
      final importer = GenshinWishImporter(
        accountRepository: accounts,
        wishRepository: wishes,
        database: database,
        gachaClient: client,
        profile: HoyoGameProfile.zenless,
      );

      final result = await importer.execute(
        injectedAuthContext: WishAuthContext(
          apiBaseUrl: 'https://public-operation-nap-sg.hoyoverse.com/common/gacha_record/api/getGachaLog',
          authkey: 'test',
          gameBiz: 'nap_global',
          additionalParams: const {'region': 'prod_gf_us'},
        ),
        bannerCodes: const ['2'],
      );

      expect(result.inserted, 1);
      final account = await accounts.getAccountByUid(
        '100000001',
        gameId: GameId.zenlessZoneZero,
      );
      expect(account?.server, 'America');
      final stored = await wishes.getWishes(accountId: account!.internalId);
      expect(stored.single.gameId, GameId.zenlessZoneZero);
      expect(stored.single.bannerType, BannerType.zzzExclusive);
      expect(stored.single.rarity, 5);
      expect(stored.single.pity, 1);
    });
  });

  test(
    'UIGF 4.2 imports and exports hkrpg and nap in both directions',
    () async {
      final database = AppDatabase.forTesting();
      addTearDown(database.close);
      final accounts = DriftAccountRepository(database);
      final wishes = DriftWishRepository(database);
      final service = UigfTransferService(
        wishRepository: wishes,
        accountRepository: accounts,
        database: database,
      );
      final payload = jsonEncode({
        'info': {
          'export_timestamp': 1767225600,
          'export_app': 'test',
          'export_app_version': '1',
          'version': 'v4.2',
        },
        'hkrpg': [
          {
            'uid': '800000001',
            'timezone': -5,
            'lang': 'en-us',
            'list': [
              {
                'gacha_id': '2003',
                'gacha_type': '11',
                'item_id': '1001',
                'count': '1',
                'time': '2026-01-01 12:00:00',
                'name': 'HSR Character',
                'item_type': 'Character',
                'rank_type': '5',
                'id': '1800000000000000001',
              },
            ],
          },
        ],
        'nap': [
          {
            'uid': '130000001',
            'timezone': -5,
            'lang': 'en-us',
            'list': [
              {
                'gacha_type': '2',
                'item_id': '2001',
                'count': '1',
                'time': '2026-01-01 12:00:00',
                'name': 'ZZZ Agent',
                'item_type': 'Agent',
                'rank_type': '4',
                'id': '1800000000000000002',
              },
            ],
          },
        ],
      });

      final inspection = service.inspectUigfFile(payload);
      expect(inspection.validation.isValid, isTrue);
      final committed = await service.commitUigfImport(
        document: inspection.document!,
      );
      expect(committed.isSuccess, isTrue);
      expect(committed.accountsProcessed, 2);
      expect(committed.wishesInserted, 2);

      final duplicatePreview = await service.previewUigfImport(
        inspection.document!,
      );
      expect(duplicatePreview.duplicateWishes, 2);
      expect(duplicatePreview.conflictWishes, 0);

      final allAccounts = await accounts.getAllAccounts();
      final exported = await service.exportAccountsToUigf(
        accountIds: allAccounts.map((account) => account.internalId).toList(),
        now: DateTime.utc(2026, 1, 2),
      );
      final decoded = jsonDecode(exported.jsonString) as Map<String, dynamic>;
      expect(decoded['hkrpg'], hasLength(1));
      expect(decoded['nap'], hasLength(1));
      final hsrPull =
          ((decoded['hkrpg'] as List).single as Map<String, dynamic>)['list']
              as List;
      expect(
        (hsrPull.single as Map<String, dynamic>)['time'],
        '2026-01-01 12:00:00',
      );
      final napPull =
          ((decoded['nap'] as List).single as Map<String, dynamic>)['list']
              as List;
      expect(
        (napPull.single as Map<String, dynamic>)['time'],
        '2026-01-01 12:00:00',
      );
      expect(
        (napPull.single as Map<String, dynamic>)['rank_type'],
        '4',
        reason: 'UIGF NAP represents S-rank as rank_type 4',
      );
      final reinspection = service.inspectUigfFile(exported.jsonString);
      expect(reinspection.validation.isValid, isTrue);
    },
  );
}
