import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/importers/genshin/gacha_log_client.dart';
import 'package:gachy/data/importers/genshin/gacha_response_mapper.dart';
import 'package:gachy/data/importers/genshin/wish_url_extractor.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/data/repositories/drift/drift_wish_repository.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/games/hoyo_game_profile.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/models/wish_auth_context.dart';
import 'package:gachy/domain/services/genshin_wish_importer.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

WishAuthContext _extract(String url, HoyoGameProfile profile) =>
    WishUrlExtractor.extractFromBytes(
      Uint8List.fromList(latin1.encode(url)),
      profile: profile,
    );

const _zzzUrl =
    'https://public-operation-nap-sg.hoyoverse.com/common/gacha_record/api/getGachaLog?authkey=SAFE&game_biz=nap_global&lang=en&real_gacha_type=2&gacha_type=2001&region=prod_gf_us';
const _hsrPath =
    'https://public-operation-hkrpg-sg.hoyoverse.com/common/gacha_record/api';

void main() {
  test('Zenless selects channels with real_gacha_type', () {
    final context = _extract(_zzzUrl, HoyoGameProfile.zenless);
    for (final pool in HoyoGameProfile.zenless.bannerCodes) {
      final query = context
          .buildGachaUri(gachaType: pool, endId: '0')
          .queryParameters;
      expect(query['real_gacha_type'], pool);
      expect(query['gacha_type'], '2001');
    }
  });

  test('Star Rail picks the method from the pool, not the cached tab', () {
    for (final cached in ['getGachaLog', 'getLdGachaLog']) {
      final context = _extract(
        '$_hsrPath/$cached?authkey=SAFE&game_biz=hkrpg_global&gacha_type=11',
        HoyoGameProfile.starRail,
      );
      String methodFor(String pool) =>
          context.buildGachaUri(gachaType: pool, endId: '0').pathSegments.last;
      for (final pool in ['11', '12', '1', '2']) {
        expect(methodFor(pool), 'getGachaLog');
      }
      expect(methodFor('21'), 'getLdGachaLog');
      expect(methodFor('22'), 'getLdGachaLog');
    }
  });

  test('Genshin requests are unchanged', () {
    final uri = WishAuthContext(
      apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
      authkey: 'SAFE',
    ).buildGachaUri(gachaType: '301', endId: '0');
    expect(uri.path, '/gacha_info/api/getGachaLog');
    expect(uri.queryParameters['gacha_type'], '301');
    expect(uri.queryParameters.containsKey('real_gacha_type'), isFalse);
  });

  test('item types resolve by localized name and then by official ID', () {
    WishItemType map(String type, GameId game, [String? id]) =>
        GachaResponseMapper.mapItemType(type, gameId: game, itemId: id);

    expect(map('Agents', GameId.zenlessZoneZero), WishItemType.character);
    expect(map('W-Engines', GameId.zenlessZoneZero), WishItemType.weapon);
    expect(map('Bangboo', GameId.zenlessZoneZero), WishItemType.companion);
    expect(map('???', GameId.zenlessZoneZero, '1191'), WishItemType.character);
    expect(map('???', GameId.zenlessZoneZero, '14119'), WishItemType.weapon);
    expect(map('???', GameId.zenlessZoneZero, '54001'), WishItemType.companion);
    expect(map('Light Cone', GameId.honkaiStarRail), WishItemType.weapon);
    expect(map('???', GameId.honkaiStarRail, '1205'), WishItemType.character);
    expect(map('???', GameId.honkaiStarRail, '23000'), WishItemType.weapon);
    expect(map('Personagem', GameId.genshinImpact), WishItemType.character);
    expect(
      map('???', GameId.genshinImpact, '10000002'),
      WishItemType.character,
    );
  });

  test('a full Zenless import keeps every channel separate', () async {
    final database = AppDatabase.forTesting();
    addTearDown(database.close);
    final accounts = DriftAccountRepository(database);
    final wishes = DriftWishRepository(database);
    final importer = GenshinWishImporter(
      accountRepository: accounts,
      wishRepository: wishes,
      database: database,
      profile: HoyoGameProfile.zenless,
      gachaClient: GachaLogClient(
        requestDelay: Duration.zero,
        httpClient: MockClient((request) async {
          final query = request.url.queryParameters;
          final pool = query['real_gacha_type']!;
          return http.Response(
            jsonEncode({
              'retcode': 0,
              'message': 'OK',
              'data': {
                'list': [
                  if (query['end_id'] == '0')
                    {
                      'uid': '1000000001',
                      'gacha_type': pool,
                      'item_id': '1191',
                      'time': '2026-01-22 12:00:00',
                      'name': 'Agent $pool',
                      'item_type': 'Agents',
                      'rank_type': '4',
                      'id': '17000000000000${pool.padLeft(5, '0')}',
                    },
                ],
              },
            }),
            200,
          );
        }),
      ),
    );

    final result = await importer.execute(
      injectedAuthContext: _extract(_zzzUrl, HoyoGameProfile.zenless),
    );

    expect(result.inserted, 6);
    final account = await accounts.getAccountByUid(
      '1000000001',
      gameId: GameId.zenlessZoneZero,
    );
    final stored = await wishes.getWishes(accountId: account!.internalId);
    expect(stored.map((wish) => wish.bannerType).toSet(), {
      BannerType.zzzExclusive,
      BannerType.zzzWEngine,
      BannerType.zzzExclusiveRescreening,
      BannerType.zzzWEngineReverberation,
      BannerType.zzzStable,
      BannerType.zzzBangboo,
    });
    expect(stored.every((wish) => wish.pity == 1), isTrue);
    expect(
      stored.every((wish) => wish.itemType == WishItemType.character),
      isTrue,
    );
  });
}
