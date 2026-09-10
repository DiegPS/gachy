import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/importers/genshin/wish_url_extractor.dart';

void main() {
  group('WishUrlExtractor Unit Tests', () {
    test('Extracts gacha URL from synthetic binary noise fixture', () {
      final bytesBuilder = BytesBuilder();

      // Binary garbage header (mimicking Chrome cache format)
      bytesBuilder.add([0x00, 0x1F, 0xFF, 0x88, 0x00, 0x04, 0x12, 0x7E]);
      bytesBuilder.add(
        utf8.encode('random noise header before cache data\x00\x00'),
      );

      // Irrelevant URL 1: Announcement
      bytesBuilder.add(
        utf8.encode(
          'https://hk4e-api.mihoyo.com/common/hk4e_global/announcement/api/getAnnList?game=hk4e&game_biz=hk4e_global&lang=en\x00\x00',
        ),
      );

      // Binary garbage middle
      bytesBuilder.add([0x00, 0x00, 0x12, 0x34, 0x56, 0x78]);

      // Irrelevant URL 2: Payment
      bytesBuilder.add(
        utf8.encode(
          'https://payment.hoyoverse.com/pay/index.html?token=12345&authkey_dummy=nope\x00',
        ),
      );

      // Older Gacha URL
      bytesBuilder.add(
        utf8.encode(
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=OLD_KEY_111&authkey_ver=1&sign_type=2&lang=en&game_biz=hk4e_global&timestamp=1000\x00',
        ),
      );

      // More binary noise
      bytesBuilder.add([0xDE, 0xAD, 0xBE, 0xEF, 0x00, 0x00]);

      // Newest Gacha URL (Webview index.html format)
      bytesBuilder.add(
        utf8.encode(
          'https://gs.hoyoverse.com/genshin/event/e20190909gacha-df01aea2/index.html?authkey_ver=1&sign_type=2&auth_appid=webview_gacha&init_type=301&gacha_id=abc1234&timestamp=2000&lang=en&device_type=mobile&game_version=OSRELWin5.4.0_R31707963_S31804705_D32491176&region=os_usa&authkey=NEWEST_SECRET_AUTHKEY_999&game_biz=hk4e_global\x00',
        ),
      );

      // Binary garbage trailer
      bytesBuilder.add([0x00, 0x01, 0x02, 0x03, 0xFF, 0xFE]);

      final rawBytes = bytesBuilder.toBytes();
      final context = WishUrlExtractor.extractFromBytes(rawBytes);

      expect(context.authkey, 'NEWEST_SECRET_AUTHKEY_999');
      expect(context.gameBiz, 'hk4e_global');
      expect(context.authkeyVer, '1');
      expect(context.signType, '2');
      expect(context.lang, 'en');
      expect(
        context.apiBaseUrl,
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog',
      );

      // Verify that buildGachaUri generates expected endpoint
      final uri = context.buildGachaUri(gachaType: '301', endId: '0');
      expect(uri.host, 'public-operation-hk4e-sg.hoyoverse.com');
      expect(uri.path, '/gacha_info/api/getGachaLog');
      expect(uri.queryParameters['gacha_type'], '301');
      expect(uri.queryParameters['end_id'], '0');
      expect(uri.queryParameters['authkey'], 'NEWEST_SECRET_AUTHKEY_999');
      expect(uri.queryParameters['auth_appid'], 'webview_gacha');
    });

    test('Transforms China webview URL to China API endpoint', () {
      final bytesBuilder = BytesBuilder();
      bytesBuilder.add(
        utf8.encode(
          'https://webstatic.mihoyo.com/hk4e/event/e20190909gacha/index.html?authkey=CHINA_KEY&authkey_ver=1&sign_type=2&lang=zh-cn&game_biz=hk4e_cn\x00',
        ),
      );

      final context = WishUrlExtractor.extractFromBytes(bytesBuilder.toBytes());
      expect(context.authkey, 'CHINA_KEY');
      expect(context.gameBiz, 'hk4e_cn');
      expect(
        context.apiBaseUrl,
        'https://public-operation-hk4e.mihoyo.com/gacha_info/api/getGachaLog',
      );
    });

    test('returns distinct candidates for live endpoint validation', () {
      final bytes = utf8.encode(
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=NEWER_KEY&timestamp=3000&game_biz=hk4e_global\x00'
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=PHYSICALLY_LAST_BUT_OLDER&timestamp=2000&game_biz=hk4e_global\x00',
      );

      final contexts = WishUrlExtractor.extractCandidatesFromBytes(
        Uint8List.fromList(bytes),
      );

      expect(contexts, hasLength(2));
      expect(contexts.first.authkey, 'PHYSICALLY_LAST_BUT_OLDER');
      expect(contexts.last.authkey, 'NEWER_KEY');
    });

    test('Throws WishUrlNotFoundException when no valid gacha URL exists', () {
      final bytes = utf8.encode(
        'No URLs here, just some text and garbage \x00\x01\x02',
      );
      expect(
        () => WishUrlExtractor.extractFromBytes(Uint8List.fromList(bytes)),
        throwsA(isA<WishUrlNotFoundException>()),
      );
    });

    test('Does not expose authkey in toString()', () {
      final bytes = utf8.encode(
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=SUPER_SECRET_KEY&game_biz=hk4e_global\x00',
      );
      final context = WishUrlExtractor.extractFromBytes(
        Uint8List.fromList(bytes),
      );

      final str = context.toString();
      expect(str.contains('SUPER_SECRET_KEY'), isFalse);
      expect(str.contains('[REDACTED]'), isTrue);
    });

    test('Rejects insecure HTTP URLs', () {
      final bytes = utf8.encode(
        'http://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=SECRET\x00',
      );
      expect(
        () => WishUrlExtractor.extractFromBytes(Uint8List.fromList(bytes)),
        throwsA(isA<WishUrlNotFoundException>()),
      );
    });

    test('Rejects non-443 ports', () {
      final bytes = utf8.encode(
        'https://public-operation-hk4e-sg.hoyoverse.com:8443/gacha_info/api/getGachaLog?authkey=SECRET\x00',
      );
      expect(
        () => WishUrlExtractor.extractFromBytes(Uint8List.fromList(bytes)),
        throwsA(isA<WishUrlNotFoundException>()),
      );
    });

    test('Rejects untrusted hosts', () {
      final bytes = utf8.encode(
        'https://attacker-domain.com/gacha_info/api/getGachaLog?authkey=SECRET\x00',
      );
      expect(
        () => WishUrlExtractor.extractFromBytes(Uint8List.fromList(bytes)),
        throwsA(isA<WishUrlNotFoundException>()),
      );
    });

    test('Rejects arbitrary web pages without gacha context', () {
      final bytes = utf8.encode(
        'https://gs.hoyoverse.com/genshin/news/index.html?authkey=SECRET\x00',
      );
      expect(
        () => WishUrlExtractor.extractFromBytes(Uint8List.fromList(bytes)),
        throwsA(isA<WishUrlNotFoundException>()),
      );
    });
  });
}
