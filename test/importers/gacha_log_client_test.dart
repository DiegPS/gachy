import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wish_tracker/data/importers/genshin/gacha_log_client.dart';
import 'package:wish_tracker/data/importers/genshin/gacha_response_mapper.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/models/wish_auth_context.dart';

void main() {
  group('GachaLogClient Unit Tests', () {
    final testAuthContext = WishAuthContext(
      apiBaseUrl: 'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
      authkey: 'MOCK_AUTHKEY_TEST',
      gameBiz: 'hk4e_global',
      lang: 'en',
    );

    test('fetchPage parses successful items correctly', () async {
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
                  'uid': '600000001',
                  'gacha_type': '301',
                  'item_id': '1001',
                  'count': '1',
                  'time': '2026-03-01 12:00:00',
                  'name': 'Columbina',
                  'lang': 'en-us',
                  'item_type': 'Character',
                  'rank_type': '5',
                  'id': '1709300000000000001',
                },
              ],
            },
          }),
          200,
        );
      });

      final client = GachaLogClient(
        httpClient: mockClient,
        requestDelay: Duration.zero,
      );

      final items = await client.fetchPage(
        authContext: testAuthContext,
        gachaType: '301',
        endId: '0',
      );

      expect(items.length, 1);
      expect(items.first['name'], 'Columbina');
      expect(items.first['rank_type'], '5');
      expect(items.first['id'], '1709300000000000001');

      final domainWish = GachaResponseMapper.mapRawItemToWish(
        raw: items.first,
        accountInternalId: 'acc_test',
        importSessionId: 'sess_1',
      );

      expect(domainWish.id, 'wish_1709300000000000001');
      expect(domainWish.itemName, 'Columbina');
      expect(domainWish.rarity, 5);
      expect(domainWish.itemType, WishItemType.character);
      expect(domainWish.bannerType, BannerType.characterEvent);
    });

    test('Throws AuthkeyExpiredException when retcode is -101', () async {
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

      final client = GachaLogClient(
        httpClient: mockClient,
        requestDelay: Duration.zero,
      );

      expect(
        () => client.fetchPage(
          authContext: testAuthContext,
          gachaType: '301',
          endId: '0',
        ),
        throwsA(isA<AuthkeyExpiredException>()),
      );
    });

    test('Throws AuthkeyInvalidException when retcode is -100', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          json.encode({
            'retcode': -100,
            'message': 'authkey error',
            'data': null,
          }),
          200,
        );
      });

      final client = GachaLogClient(
        httpClient: mockClient,
        requestDelay: Duration.zero,
      );

      expect(
        () => client.fetchPage(
          authContext: testAuthContext,
          gachaType: '301',
          endId: '0',
        ),
        throwsA(isA<AuthkeyInvalidException>()),
      );
    });

    test(
      'Does not misreport a generic -101 parameter error as expiry',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response(
            json.encode({
              'retcode': -101,
              'message': 'parameter error',
              'data': null,
            }),
            200,
          );
        });

        final client = GachaLogClient(
          httpClient: mockClient,
          requestDelay: Duration.zero,
        );

        expect(
          () => client.fetchPage(
            authContext: testAuthContext,
            gachaType: '301',
            endId: '0',
          ),
          throwsA(
            isA<GachaApiException>().having(
              (error) => error.retcode,
              'retcode',
              -101,
            ),
          ),
        );
      },
    );

    test('Retries with backoff when retcode is -110 (rate limit)', () async {
      int calls = 0;
      final mockClient = MockClient((request) async {
        calls++;
        if (calls == 1) {
          return http.Response(
            json.encode({'retcode': -110, 'message': 'visit too frequently'}),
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
                  'uid': '600000001',
                  'gacha_type': '301',
                  'time': '2026-03-01 12:00:00',
                  'name': 'Slingshot',
                  'item_type': 'Weapon',
                  'rank_type': '3',
                  'id': '10001',
                },
              ],
            },
          }),
          200,
        );
      });

      final client = GachaLogClient(
        httpClient: mockClient,
        requestDelay: Duration.zero,
        retryDelay: const Duration(milliseconds: 10),
      );

      final items = await client.fetchPage(
        authContext: testAuthContext,
        gachaType: '301',
        endId: '0',
      );

      expect(calls, 2);
      expect(items.length, 1);
      expect(items.first['name'], 'Slingshot');
    });
  });
}
