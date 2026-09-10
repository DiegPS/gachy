// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 5))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/genshin/gacha_log_client.dart';
import 'package:wish_tracker/data/importers/genshin/genshin_log_parser.dart';
import 'package:wish_tracker/data/importers/genshin/web_cache_locator.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_backup_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/backup_record.dart';
import 'package:wish_tracker/domain/services/genshin_wish_importer.dart';
import 'package:wish_tracker/platform/windows/process/process_detector.dart';

void main() {
  test('Phase 3.1 Final Real Live Import & Sanitized Audit Report', () async {
    // 1. Detect game installation
    final installInfo = await GenshinLogParser.locateAndParse(
      checkExists: true,
    );
    expect(installInfo, isNotNull);
    final gameDataDir = installInfo!.gameDataDir;
    final processRunning = ProcessDetector.checkGameRunning();

    // 2. Detect cache file
    final data2Path = await WebCacheLocator.locateData2File(gameDataDir);
    expect(data2Path.isNotEmpty, isTrue);

    // 3. Connect to real production database
    final db = await AppDatabase.createProduction();
    final accountRepo = DriftAccountRepository(db);
    final wishRepo = DriftWishRepository(db);

    try {
      final importer = GenshinWishImporter(
        accountRepository: accountRepo,
        wishRepository: wishRepo,
        database: db,
        gachaClient: GachaLogClient(
          requestDelay: const Duration(milliseconds: 500),
        ),
      );

      // Perform real live import across all 4 active banners
      final result = await importer.execute(
        fullRescan: false,
        bannerCodes: ['301', '400', '302', '200'],
      );

      expect(result.account, isNotNull);
      final account = result.account!;
      final totalInDb = await wishRepo.getWishCount(
        accountId: account.internalId,
      );

      final splitParts = p.split(data2Path);
      final cacheRelative = splitParts.length > 3
          ? splitParts.sublist(splitParts.length - 3).join(r'\')
          : data2Path;

      print('\n======================================================');
      print('PHASE 3.1 FINAL SANITIZED IMPORT REPORT');
      print('======================================================');
      print(
        'Genshin Detected: YES (Global: ${installInfo.isGlobal}, gameDir: ${installInfo.gameDir}, running: $processRunning)',
      );
      print('Cache Detected: YES ($cacheRelative)');
      print('UID Masked: ${account.maskedUid} (Server: ${account.server})');
      print('Records Checked: ${result.detected}');
      print('Records Inserted: ${result.inserted}');
      print('Records Duplicated: ${result.duplicates}');
      print('Conflicts: ${result.conflicts}');
      print('SQLite Final Total: $totalInDb');
      print('------------------------------------------------------');
      print('Banner Pagination Termination Reasons:');
      for (final entry in result.bannerTerminationReasons.entries) {
        print('  - Banner ${entry.key}: ${entry.value}');
      }
      print('======================================================\n');

      expect(result.duplicates, result.detected);
      expect(result.inserted, 0);
      expect(totalInDb, 1184);

      // Verify zero persistence across all required scopes
      final forbiddenSubstrings = ['authkey=', 'webview_gacha', 'authkey_ver='];

      // 1. All SQLite tables
      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';",
          )
          .get();
      for (final t in tableRows) {
        final rows = await db
            .customSelect('SELECT * FROM ${t.read<String>('name')};')
            .get();
        for (final r in rows) {
          final s = r.data.toString();
          for (final f in forbiddenSubstrings) {
            expect(
              s.contains(f),
              isFalse,
              reason: 'Found $f in table ${t.read<String>('name')}',
            );
          }
        }
      }

      // 2. Import Sessions
      final sessions = await db.importSessionDao.getSessionsForAccount(
        account.internalId,
      );
      for (final s in sessions) {
        for (final f in forbiddenSubstrings) {
          expect(s.id.contains(f), isFalse);
        }
      }

      // 3. Settings
      final settings = await db.settingsDao.getSettings();
      if (settings != null) {
        final sStr = settings.toString();
        for (final f in forbiddenSubstrings) {
          expect(sStr.contains(f), isFalse);
        }
      }

      // 4. Backup metadata
      final backupRepo = DriftBackupRepository(db);
      final snapshot = await backupRepo.createSnapshot(
        type: BackupType.beforeImport,
      );
      for (final f in forbiddenSubstrings) {
        expect(snapshot.note?.contains(f) ?? false, isFalse);
      }
      final exportedJson = await backupRepo.exportBackupJson();
      for (final f in forbiddenSubstrings) {
        expect(exportedJson.contains(f), isFalse);
      }
    } finally {
      await db.close();
    }
  });
}
