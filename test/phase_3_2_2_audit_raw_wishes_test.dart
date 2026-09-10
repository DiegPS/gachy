// ignore_for_file: avoid_print
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';

void main() {
  test(
    'Phase 3.2.2 - Direct Production SQLite Audit & Fingerprint',
    tags: ['local-machine'],
    () async {
      final dbFile = await AppPaths.getDatabaseFile();
      final dbPath = dbFile.path;
      print('=== PRODUCTION DB FINGERPRINT & AUDIT ===');
      print('Database path: $dbPath');

      final bytes = await dbFile.readAsBytes();
      final sha256Hash = sha256.convert(bytes).toString();
      expect(sha256Hash, hasLength(64));
      print('Database SHA-256: $sha256Hash');
      print('Database File Size: ${bytes.length} bytes');

      final db = await AppDatabase.createProduction();
      try {
        // Prove total counts
        final totalRow = await db
            .customSelect('SELECT COUNT(*) as total FROM wishes;')
            .getSingle();
        final totalCount = totalRow.read<int>('total');

        final charRow = await db
            .customSelect(
              "SELECT COUNT(*) as total FROM wishes WHERE gacha_type IN ('301', '400');",
            )
            .getSingle();
        final charCount = charRow.read<int>('total');

        final weaponRow = await db
            .customSelect(
              "SELECT COUNT(*) as total FROM wishes WHERE gacha_type = '302';",
            )
            .getSingle();
        final weaponCount = weaponRow.read<int>('total');

        final standardRow = await db
            .customSelect(
              "SELECT COUNT(*) as total FROM wishes WHERE gacha_type = '200';",
            )
            .getSingle();
        final standardCount = standardRow.read<int>('total');

        print('Database row count: $totalCount');
        print('Character event rows: $charCount');
        print('Weapon: $weaponCount');
        print('Standard: $standardCount');

        expect(totalCount, greaterThan(0));
        expect(charCount, greaterThanOrEqualTo(0));
        expect(weaponCount, greaterThanOrEqualTo(0));
        expect(standardCount, greaterThanOrEqualTo(0));
        expect(
          charCount + weaponCount + standardCount,
          lessThanOrEqualTo(totalCount),
        );

        // Print the current character-event 5★ rows without freezing the test
        // to a database snapshot that becomes obsolete after synchronization.
        final rows = await db
            .customSelect(
              "SELECT id, external_wish_id, time, item_name, item_id, gacha_type, rarity, banner_id, banner_name, result "
              "FROM wishes WHERE rarity = 5 AND gacha_type IN ('301', '400') "
              "ORDER BY time ASC, external_wish_id ASC;",
            )
            .get();

        print(
          '\n=== RAW CHARACTER EVENT 5★ ROWS IN PRODUCTION SQLITE (${rows.length}) ===',
        );
        int idx = 0;
        for (final r in rows) {
          idx++;
          final rawTime = r.data['time'];
          final rawTimeInt = rawTime is int
              ? rawTime
              : (rawTime is DateTime
                    ? rawTime.millisecondsSinceEpoch ~/ 1000
                    : int.tryParse(rawTime.toString()) ?? 0);
          final dtUtc = DateTime.fromMillisecondsSinceEpoch(
            rawTimeInt * 1000,
            isUtc: true,
          );
          final dtLocal = DateTime.fromMillisecondsSinceEpoch(
            rawTimeInt * 1000,
            isUtc: false,
          );

          final itemName = r.data['item_name']?.toString() ?? '';
          final itemId = r.data['item_id']?.toString();
          final extId = r.data['external_wish_id']?.toString();
          final gType = r.data['gacha_type']?.toString() ?? '';
          final bannerId = r.data['banner_id']?.toString();
          final bannerName = r.data['banner_name']?.toString();
          final result = r.data['result']?.toString() ?? '';

          final maskedExtId = extId != null && extId.length > 8
              ? '${extId.substring(0, 4)}...${extId.substring(extId.length - 4)}'
              : extId;

          print(
            '[$idx] $itemName | raw_time: $rawTimeInt | UTC: ${dtUtc.toIso8601String()} | Local: ${dtLocal.toIso8601String()} | item_id: $itemId | ext_id: $maskedExtId | gacha_type: $gType | banner_id: $bannerId | banner_name: $bannerName | cached_result: $result',
          );
        }
        print(
          '========================================================================\n',
        );
      } finally {
        await db.close();
      }
    },
  );
}
