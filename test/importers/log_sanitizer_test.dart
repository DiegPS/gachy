import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/importers/genshin/log_sanitizer.dart';

void main() {
  group('LogSanitizer Unit Tests', () {
    test('sanitizeUrl strips query parameters containing authkey and others', () {
      const url =
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=secret_12345&lang=en&gacha_type=301';
      final sanitized = LogSanitizer.sanitizeUrl(url);

      expect(
        sanitized,
        'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?[QUERY_REDACTED]',
      );
      expect(sanitized.contains('secret_12345'), isFalse);
      expect(sanitized.contains('authkey'), isFalse);
    });

    test('sanitizeUrl handles webview URL with many parameters', () {
      const webviewUrl =
          'https://gs.hoyoverse.com/genshin/event/e20190909gacha-df01aea2/index.html?authkey_ver=1&sign_type=2&authkey=VERY_SENSITIVE_KEY&game_biz=hk4e_global';
      final sanitized = LogSanitizer.sanitizeUrl(webviewUrl);

      expect(
        sanitized,
        'https://gs.hoyoverse.com/genshin/event/e20190909gacha-df01aea2/index.html?[QUERY_REDACTED]',
      );
      expect(sanitized.contains('VERY_SENSITIVE_KEY'), isFalse);
    });

    test('sanitizeUrl handles invalid URLs gracefully', () {
      expect(LogSanitizer.sanitizeUrl('not a url'), '[REDACTED_INVALID_URL]');
      expect(LogSanitizer.sanitizeUrl(''), '[REDACTED_INVALID_URL]');
      expect(LogSanitizer.sanitizeUrl('://invalid'), '[REDACTED_INVALID_URL]');
    });

    test(
      'sanitizeAuthkey redacts standalone and embedded authkeys in strings',
      () {
        const logLine =
            'Request failed with URL: getGachaLog?authkey=ABC123XYZ&lang=en';
        final cleaned = LogSanitizer.sanitizeAuthkey(logLine);

        expect(
          cleaned,
          'Request failed with URL: getGachaLog?authkey=[REDACTED]&lang=en',
        );
        expect(cleaned.contains('ABC123XYZ'), isFalse);
      },
    );

    test('sanitizeAuthkey handles authkey at end of line or before quotes', () {
      const text1 = 'key is authkey=SECRET_TOKEN';
      expect(LogSanitizer.sanitizeAuthkey(text1), 'key is authkey=[REDACTED]');

      const text2 = '{"url": "https://test.com?authkey=SECRET_TOKEN"}';
      expect(
        LogSanitizer.sanitizeAuthkey(text2),
        '{"url": "https://test.com?authkey=[REDACTED]"}',
      );
    });

    test('sanitize cleans both URLs and parameters in arbitrary text', () {
      const errorText =
          'HttpException: 500 on https://api.hoyoverse.com/getGachaLog?authkey=TOKEN_123&size=20';
      final cleaned = LogSanitizer.sanitize(errorText);

      expect(cleaned.contains('TOKEN_123'), isFalse);
      expect(cleaned.contains('[QUERY_REDACTED]'), isTrue);
    });

    test('maskUid masks typical 9-digit UID correctly', () {
      expect(LogSanitizer.maskUid('600123421'), '600******21');
      expect(LogSanitizer.maskUid('600555777'), '600******77');
    });

    test('maskUid handles short, empty, and null UIDs gracefully', () {
      expect(LogSanitizer.maskUid(null), '***');
      expect(LogSanitizer.maskUid(''), '***');
      expect(LogSanitizer.maskUid('123'), '***');
      expect(LogSanitizer.maskUid('1234'), '****');
      expect(LogSanitizer.maskUid('12345'), '1******5');
      expect(LogSanitizer.maskUid('1800123456'), '180******56');
    });

    test('sanitizeUid masks user identifiers embedded in diagnostic logs', () {
      const log1 = 'Target Account: UID 600654321 (America)';
      expect(
        LogSanitizer.sanitizeUid(log1),
        'Target Account: UID 600******21 (America)',
      );

      const log2 = 'Import completed for account uid: "600555777"';
      expect(
        LogSanitizer.sanitizeUid(log2),
        'Import completed for account uid: "600******77"',
      );

      const log3 = 'Session internalId: acc_600654321';
      expect(
        LogSanitizer.sanitizeUid(log3),
        'Session internalId: acc_600******21',
      );

      // JSON and dictionary formats
      const json1 = '{"uid": "600654321", "gacha_type": "301"}';
      expect(
        LogSanitizer.sanitizeUid(json1),
        '{"uid": "600******21", "gacha_type": "301"}',
      );

      const json2 = '{"uid":"600654321"}';
      expect(LogSanitizer.sanitizeUid(json2), '{"uid":"600******21"}');

      const json3 = "{'uid': '600654321'}";
      expect(LogSanitizer.sanitizeUid(json3), "{'uid': '600******21'}");

      const jsonNumeric = '{"uid": 600654321}';
      expect(LogSanitizer.sanitizeUid(jsonNumeric), '{"uid": 600******21}');

      // Alternate keys: user_id, account_id, target_uid
      const altKey1 = 'export error for user_id: "600654321"';
      expect(
        LogSanitizer.sanitizeUid(altKey1),
        'export error for user_id: "600******21"',
      );

      const altKey2 = 'target_uid = 600654321';
      expect(LogSanitizer.sanitizeUid(altKey2), 'target_uid = 600******21');

      // Natural language prefixes
      const nl1 = 'Error loading profile for User 600654321 on America';
      expect(
        LogSanitizer.sanitizeUid(nl1),
        'Error loading profile for User 600******21 on America',
      );

      const nl2 = 'Deleted records for Account 600654321';
      expect(
        LogSanitizer.sanitizeUid(nl2),
        'Deleted records for Account 600******21',
      );
    });

    test('maskUid is idempotent when applied to already masked UID', () {
      expect(LogSanitizer.maskUid('600******21'), '600******21');
      expect(LogSanitizer.maskUid('***'), '***');
    });

    test('sanitize performs comprehensive redaction of authkey, URLs, and UIDs', () {
      const fullLog =
          'User UID 600654321 failed to query https://public-operation-hk4e-sg.hoyoverse.com/getGachaLog?authkey=SUPER_SECRET_KEY&gacha_type=301';
      final cleaned = LogSanitizer.sanitize(fullLog);

      expect(cleaned.contains('SUPER_SECRET_KEY'), isFalse);
      expect(cleaned.contains('600654321'), isFalse);
      expect(cleaned.contains('600******21'), isTrue);
      expect(cleaned.contains('[QUERY_REDACTED]'), isTrue);
    });
  });
}
