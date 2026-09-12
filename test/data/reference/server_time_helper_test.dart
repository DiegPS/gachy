import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/reference/server_time_helper.dart';
import 'package:gachy/domain/services/genshin_wish_importer.dart';
import 'package:gachy/domain/games/game_id.dart';

void main() {
  group('Mainland China server resolution', () {
    test('recognizes official HoYoverse region codes', () {
      expect(
        ServerRegion.resolve(regionCode: 'cn_gf01'),
        ServerRegion.chinaOfficial,
      );
      expect(
        ServerRegion.resolve(regionCode: 'cn_qd01'),
        ServerRegion.chinaChannel,
      );
    });

    test('recognizes persisted display names and Chinese server names', () {
      expect(
        ServerRegion.resolve(accountServer: 'China (Official)'),
        ServerRegion.chinaOfficial,
      );
      expect(
        ServerRegion.resolve(accountServer: 'China (Channel)'),
        ServerRegion.chinaChannel,
      );
      expect(
        ServerRegion.resolve(accountServer: '天空岛'),
        ServerRegion.chinaOfficial,
      );
      expect(
        ServerRegion.resolve(accountServer: '世界树'),
        ServerRegion.chinaChannel,
      );
    });

    test('uses UID prefixes without misclassifying modern Asia UIDs', () {
      expect(
        ServerRegion.resolve(uid: '123456789'),
        ServerRegion.chinaOfficial,
      );
      expect(
        ServerRegion.resolve(uid: '223456789'),
        ServerRegion.chinaOfficial,
      );
      expect(ServerRegion.resolve(uid: '523456789'), ServerRegion.chinaChannel);
      expect(ServerRegion.resolve(uid: '1801234567'), ServerRegion.asia);
    });

    test('converts Mainland China API wall time with fixed UTC+8', () {
      final utc = ServerTimeHelper.parseApiServerTimeToUtc(
        '2026-03-02 14:00:00',
        region: ServerRegion.chinaOfficial,
      );

      expect(utc, DateTime.utc(2026, 3, 2, 6));
      expect(ServerRegion.chinaOfficial.offsetHours, 8);
      expect(ServerRegion.chinaChannel.offsetHours, 8);
    });

    test('import account identity prefers the authenticated region code', () {
      expect(
        GenshinWishImporter.inferServerFromUid(
          '123456789',
          regionCode: 'cn_qd01',
        ),
        'China (Channel)',
      );
    });
  });

  group('Star Rail and Zenless server resolution', () {
    test('recognizes game-specific official region codes', () {
      expect(
        ServerRegion.resolve(regionCode: 'prod_official_usa'),
        ServerRegion.america,
      );
      expect(
        ServerRegion.resolve(regionCode: 'prod_official_eur'),
        ServerRegion.europe,
      );
      expect(
        ServerRegion.resolve(regionCode: 'prod_official_asia'),
        ServerRegion.asia,
      );
      expect(
        ServerRegion.resolve(regionCode: 'prod_gf_us'),
        ServerRegion.america,
      );
      expect(
        ServerRegion.resolve(regionCode: 'prod_gf_eu'),
        ServerRegion.europe,
      );
      expect(ServerRegion.resolve(regionCode: 'prod_gf_jp'), ServerRegion.asia);
      expect(
        ServerRegion.resolve(regionCode: 'prod_gf_sg'),
        ServerRegion.twHkMo,
      );
    });

    test('uses Zenless UID prefixes only inside the Zenless namespace', () {
      expect(
        ServerRegion.resolve(uid: '1000548582', gameId: GameId.zenlessZoneZero),
        ServerRegion.america,
      );
      expect(
        ServerRegion.resolve(uid: '1500023229', gameId: GameId.zenlessZoneZero),
        ServerRegion.europe,
      );
      expect(
        ServerRegion.resolve(uid: '1300000001', gameId: GameId.zenlessZoneZero),
        ServerRegion.asia,
      );
      expect(
        ServerRegion.resolve(uid: '1300000001'),
        ServerRegion.chinaOfficial,
      );
    });
  });
}
