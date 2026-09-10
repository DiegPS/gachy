import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/repositories/drift/drift_backup_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_weapon_fate_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/backup_record.dart';
import 'package:wish_tracker/domain/models/weapon_fate_state.dart';
import 'package:wish_tracker/domain/repositories/wish_repository.dart';

void main() {
  late Directory temporaryDirectory;
  late AppDatabase database;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'wish_tracker_safety_',
    );
    AppPaths.setOverrideBaseDirectory(temporaryDirectory.path);
    database = AppDatabase.forTesting();
    await database.accountDao.insertAccount(
      AccountsTableCompanion.insert(
        id: 'account-a',
        uid: const Value('600123456'),
        createdAt: DateTime.utc(2026, 1, 1),
        lastUsedAt: DateTime.utc(2026, 1, 1),
      ),
    );
  });

  tearDown(() async {
    await database.close();
    AppPaths.setOverrideBaseDirectory(null);
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test(
    'SQLite snapshot is a verified file and restores database content',
    () async {
      await _insertWish(database, index: 1);
      final repository = DriftBackupRepository(database);

      final snapshot = await repository.createSnapshot(type: BackupType.manual);
      expect(snapshot.filePath, isNotNull);
      expect(await File(snapshot.filePath!).length(), greaterThan(100));

      await _insertWish(database, index: 2);
      expect(await database.wishDao.getWishCount(accountId: 'account-a'), 2);

      await repository.restoreSnapshot(snapshot.id);
      expect(await database.wishDao.getWishCount(accountId: 'account-a'), 1);
      expect(
        (await repository.getSnapshots()).where(
          (item) => item.type == BackupType.beforeRestore,
        ),
        isNotEmpty,
      );
    },
  );

  test('full JSON archive restores every persisted content table', () async {
    await _insertWish(database, index: 1);
    await database.resourceDao.saveResources(
      ResourcesTableCompanion.insert(
        accountId: 'account-a',
        updatedAt: DateTime.utc(2026, 1, 2),
        primogems: const Value(1600),
      ),
    );
    await _insertEveryRemainingContentType(database);
    final repository = DriftBackupRepository(database);
    final archive = await repository.exportBackupJson();
    final exportedTables = _archiveTables(archive);

    expect(exportedTables.keys, containsAll(_persistedContentTables));
    for (final table in _persistedContentTables) {
      expect(
        exportedTables[table],
        isNotEmpty,
        reason: '$table must be represented in the full archive fixture',
      );
    }
    final expectedHash = _archiveContentHash(exportedTables);

    // Destroy every user-owned content row before restoring. Backup records are
    // intentionally excluded because they describe local recovery points.
    await database.customStatement('DELETE FROM accounts');
    await database.customStatement('DELETE FROM settings');
    await database.customStatement('DELETE FROM ugc_records');
    expect(await repository.importBackupJson(archive), isTrue);
    expect(await database.wishDao.getWishCount(accountId: 'account-a'), 1);
    expect(
      (await database.resourceDao.getResources('account-a'))?.primogems,
      1600,
    );
    final restoredTables = _archiveTables(await repository.exportBackupJson());
    expect(_archiveContentHash(restoredTables), expectedHash);

    final integrity = await database
        .customSelect('PRAGMA integrity_check')
        .get();
    expect(integrity.single.data.values.single, 'ok');
    final foreignKeyViolations = await database
        .customSelect('PRAGMA foreign_key_check')
        .get();
    expect(foreignKeyViolations, isEmpty);
  });

  test('archives from pre-release schemas are rejected', () async {
    await _insertWish(database, index: 1);
    final repository = DriftBackupRepository(database);
    final decoded =
        jsonDecode(await repository.exportBackupJson()) as Map<String, dynamic>;
    decoded['schemaVersion'] = 8;
    final tables = decoded['tables'] as Map<String, dynamic>;
    tables.remove('wish_sync_checkpoints');
    tables.remove('wish_sync_manifest');

    expect(await repository.importBackupJson(jsonEncode(decoded)), isFalse);
  });

  test('pre-Wishi development archives are rejected', () async {
    await _insertWish(database, index: 1);
    final repository = DriftBackupRepository(database);
    final decoded =
        jsonDecode(await repository.exportBackupJson()) as Map<String, dynamic>;
    decoded['format'] = 'WishTrackerBackup';

    expect(await repository.importBackupJson(jsonEncode(decoded)), isFalse);
  });

  test(
    'a completed import is covered by one verified post-import snapshot',
    () async {
      await _insertWish(database, index: 1);
      final completedAt = DateTime.now().toUtc();
      await database.importSessionDao.insertSession(
        ImportSessionsTableCompanion.insert(
          id: 'completed-import',
          accountId: 'account-a',
          source: 'automatic',
          startedAt: completedAt.subtract(const Duration(seconds: 1)),
          completedAt: Value(completedAt),
          recordsDetected: const Value(1),
          recordsAdded: const Value(1),
          status: const Value('completed'),
        ),
      );

      final repository = DriftBackupRepository(database);
      final created = await repository.ensurePostImportSnapshot();

      expect(created, isNotNull);
      expect(created!.type, BackupType.afterImport);
      expect(created.accountsCount, 1);
      expect(created.wishesCount, 1);
      expect(await File(created.filePath!).exists(), isTrue);
      expect(await repository.ensurePostImportSnapshot(), isNull);

      // A stale catalog row must never suppress recovery if the physical
      // recovery point disappeared or became unreadable.
      await File(created.filePath!).delete();
      final repaired = await repository.ensurePostImportSnapshot();
      expect(repaired, isNotNull);
      expect(await File(repaired!.filePath!).exists(), isTrue);
      expect(
        (await repository.getSnapshots()).where(
          (snapshot) => snapshot.type == BackupType.afterImport,
        ),
        hasLength(1),
      );
    },
  );

  test('current and session-baseline recoveries remain while manual copies stay separate', () async {
    final repository = DriftBackupRepository(database);
    final manual = await repository.createSnapshot(type: BackupType.manual);
    final first = await repository.createSnapshot(
      type: BackupType.beforeImport,
    );
    await repository.createSnapshot(type: BackupType.autoSnapshot);
    await repository.createSnapshot(type: BackupType.afterImport);

    final automatic = (await repository.getSnapshots())
        .where(
          (snapshot) =>
              snapshot.type == BackupType.autoSnapshot ||
              snapshot.type == BackupType.beforeImport ||
              snapshot.type == BackupType.afterImport,
        )
        .toList();
    expect(automatic, hasLength(2));
    expect(
      automatic.map((snapshot) => snapshot.type),
      containsAll([BackupType.beforeImport, BackupType.afterImport]),
    );
    expect(await File(first.filePath!).exists(), isTrue);
    expect(await File(manual.filePath!).exists(), isTrue);
    expect(
      (await repository.getSnapshots()).where(
        (snapshot) => snapshot.type == BackupType.manual,
      ),
      hasLength(1),
    );
  });

  test('manual snapshot retention can be explicitly unlimited', () async {
    await database.settingsDao.saveSettings(
      const SettingsTableCompanion(
        id: Value('global'),
        maxAutomaticSnapshots: Value(0),
      ),
    );
    final repository = DriftBackupRepository(database);
    await repository.createSnapshot(type: BackupType.manual);
    await repository.createSnapshot(type: BackupType.manual);
    await repository.createSnapshot(type: BackupType.manual);

    expect(
      (await repository.getSnapshots()).where(
        (snapshot) => snapshot.type == BackupType.manual,
      ),
      hasLength(3),
    );
  });

  test('Fate Points are isolated by account and weapon banner', () async {
    final repository = DriftWeaponFateRepository(database);
    await repository.saveState(
      WeaponFateState(
        accountId: 'account-a',
        bannerId: 'weapon-7.0-phase-2',
        fatePoints: 1,
        updatedAt: DateTime.utc(2026, 9, 9),
      ),
    );

    expect(
      (await repository.getState(
        accountId: 'account-a',
        bannerId: 'weapon-7.0-phase-2',
      ))?.fatePoints,
      1,
    );
    expect(
      await repository.getState(
        accountId: 'account-a',
        bannerId: 'weapon-7.1-phase-1',
      ),
      isNull,
    );
  });

  test(
    'cursor pagination returns the entire history without overlap',
    () async {
      for (var index = 0; index < 450; index++) {
        await _insertWish(database, index: index);
      }
      final repository = DriftWishRepository(database);
      final ids = <String>{};
      WishCursor? cursor;
      var totalLoaded = 0;
      do {
        final page = await repository.getWishPage(
          accountId: 'account-a',
          cursor: cursor,
          pageSize: 200,
        );
        ids.addAll(page.items.map((wish) => wish.id));
        totalLoaded += page.items.length;
        expect(page.totalCount, 450);
        cursor = page.nextCursor;
      } while (cursor != null);

      expect(totalLoaded, 450);
      expect(ids.length, 450);
    },
  );
}

Future<void> _insertWish(AppDatabase database, {required int index}) {
  return database.wishDao.insertWish(
    WishesTableCompanion.insert(
      id: 'wish-$index',
      accountId: 'account-a',
      time: DateTime.utc(2026, 1, 1).add(Duration(seconds: index)),
      itemName: 'Item $index',
      itemType: 'weapon',
      rarity: 3,
      gachaType: '302',
      bannerType: 'weapon_event',
      source: 'manual',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );
}

const _persistedContentTables = <String>{
  'accounts',
  'import_sessions',
  'wishes',
  'resources',
  'planner_targets',
  'income_sources',
  'settings',
  'ugc_records',
  'weapon_fate_states',
  'wish_sync_checkpoints',
  'wish_sync_manifest',
};

Future<void> _insertEveryRemainingContentType(AppDatabase database) async {
  final now = DateTime.utc(2026, 1, 2, 3, 4, 5);
  await database.importSessionDao.insertSession(
    ImportSessionsTableCompanion.insert(
      id: 'session-a',
      accountId: 'account-a',
      source: 'uigf',
      sourceLang: const Value('es'),
      startedAt: now,
      completedAt: Value(now.add(const Duration(seconds: 1))),
      recordsDetected: const Value(1),
      recordsAdded: const Value(1),
    ),
  );
  await database.plannerDao.saveTarget(
    PlannerTargetsTableCompanion.insert(
      id: 'target-a',
      accountId: 'account-a',
      name: 'Columbina',
      itemType: 'character',
      desiredState: 'C0',
      priority: 'hard_lock',
      estimatedDate: now.add(const Duration(days: 30)),
      note: const Value('archive fixture'),
      createdAt: now,
      updatedAt: now,
    ),
  );
  await database.plannerDao.saveIncomeSource(
    IncomeSourcesTableCompanion.insert(
      id: 'income-a',
      accountId: 'account-a',
      name: 'Commissions',
      amount: 60,
      frequency: 'daily',
      startDate: now,
      endDate: now.add(const Duration(days: 30)),
      createdAt: now,
      updatedAt: now,
    ),
  );
  await database.settingsDao.saveSettings(
    const SettingsTableCompanion(
      id: Value('global'),
      themeMode: Value('light'),
      language: Value('es'),
      lastActiveAccountId: Value('account-a'),
    ),
  );
  await database.ugcRecordDao.insertOrIgnoreRecords([
    UgcRecordsTableCompanion.insert(
      id: '900000000000000001',
      uid: '600123456',
      scheduleId: 'ugc-schedule-a',
      itemType: 'avatar',
      itemId: 'ugc-item-a',
      itemName: 'UGC Item',
      rankType: '5',
      timeUtc: now,
      originalLocalTime: '2026-01-02 03:04:05',
      opGachaType: '100',
      timezone: -6,
      lang: const Value('es'),
      createdAt: now,
    ),
  ]);
  await database.weaponFateDao.saveState(
    WeaponFateStatesTableCompanion.insert(
      accountId: 'account-a',
      bannerId: 'weapon-archive-fixture',
      fatePoints: 1,
      selectedWeaponItemId: const Value('weapon-a'),
      updatedAt: now,
    ),
  );
  await database.wishSyncDao.upsertCheckpoint(
    WishSyncCheckpointsTableCompanion.insert(
      accountId: 'account-a',
      gachaType: '302',
      anchorWishId: const Value('remote-wish-a'),
      anchorWishTime: Value(now),
      lastSuccessfulSyncAt: now,
      remoteWindowExhausted: const Value(true),
      knownRemoteCount: const Value(1),
      manifestDigest: 'fixture-digest',
      incrementalRuns: const Value(2),
    ),
  );
  await database.wishSyncDao.upsertManifestEntries([
    WishSyncManifestTableCompanion.insert(
      accountId: 'account-a',
      gachaType: '302',
      externalWishId: 'remote-wish-a',
      wishTime: now,
      firstObservedAt: now,
      lastObservedAt: now,
    ),
  ]);
}

Map<String, dynamic> _archiveTables(String archive) {
  final decoded = jsonDecode(archive) as Map<String, dynamic>;
  return Map<String, dynamic>.from(decoded['tables'] as Map);
}

String _archiveContentHash(Map<String, dynamic> tables) {
  Object? canonicalize(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      return {for (final key in keys) key: canonicalize(value[key])};
    }
    if (value is List) {
      final rows = value.map(canonicalize).toList();
      rows.sort((left, right) => jsonEncode(left).compareTo(jsonEncode(right)));
      return rows;
    }
    return value;
  }

  return sha256
      .convert(utf8.encode(jsonEncode(canonicalize(tables))))
      .toString();
}
