import 'dart:convert';
import 'dart:io';

import '../../../domain/models/backup_record.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../database/app_database.dart';
import '../../database/mappers/database_mappers.dart';
import '../../../core/paths/app_paths.dart';

class BackupFormatException implements Exception {
  final String message;

  const BackupFormatException(this.message);

  @override
  String toString() => message;
}

class DriftBackupRepository implements BackupRepository {
  static const int _formatVersion = 1;
  static const String _formatName = 'GachyBackup';
  static const List<String> _contentTables = [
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
  ];

  static const List<String> _deleteOrder = [
    'wishes',
    'import_sessions',
    'resources',
    'planner_targets',
    'income_sources',
    'ugc_records',
    'weapon_fate_states',
    'wish_sync_manifest',
    'wish_sync_checkpoints',
    'settings',
    'accounts',
  ];

  final AppDatabase _db;
  bool _sessionRecoveryInitialized = false;
  String? _sessionBaselineId;
  String? _priorRecoveryId;

  DriftBackupRepository(this._db);

  @override
  Future<List<BackupRecord>> getSnapshots() async {
    final entries = await _db.backupDao.getSnapshots();
    return entries.map((e) => e.toDomain()).toList();
  }

  @override
  Future<BackupRecord> createSnapshot({
    required BackupType type,
    String? note,
  }) async {
    await _initializeSessionRecoverySlots();
    final accounts = await _db.accountDao.getAllAccounts();
    int totalWishes = 0;
    for (final acc in accounts) {
      totalWishes += await _db.wishDao.getWishCount(accountId: acc.id);
    }

    final recordId = 'snap_${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now().toUtc();
    final backupDir = await AppPaths.backupDirectory;
    final snapshotFile = File(
      '${backupDir.path}${Platform.pathSeparator}$recordId.sqlite3',
    );

    try {
      await _writeConsistentSnapshot(
        snapshotFile,
        expectedAccounts: accounts.length,
        expectedWishes: totalWishes,
      );
      final fileSize = await snapshotFile.length();
      final record = BackupRecord(
        id: recordId,
        timestamp: now,
        type: type,
        accountsCount: accounts.length,
        wishesCount: totalWishes,
        fileSizeBytes: fileSize,
        note: note ?? 'Point-in-time safety snapshot',
        filePath: snapshotFile.path,
      );
      await _db.backupDao.insertSnapshot(record.toCompanion());
      await _applySnapshotRetention();
      return record;
    } catch (_) {
      try {
        await _db.backupDao.deleteSnapshot(recordId);
      } catch (_) {
        // Preserve the original snapshot/rotation failure.
      }
      if (await snapshotFile.exists()) await snapshotFile.delete();
      rethrow;
    }
  }

  @override
  Future<BackupRecord?> ensurePostImportSnapshot() async {
    await _initializeSessionRecoverySlots();
    final completed = await _db.customSelect('''
      SELECT id, completed_at
      FROM import_sessions
      WHERE status = 'completed'
        AND records_added > 0
        AND completed_at IS NOT NULL
      ORDER BY completed_at DESC
      LIMIT 1
    ''').getSingleOrNull();
    if (completed == null) return null;

    final completedAt = DateTime.fromMillisecondsSinceEpoch(
      completed.read<int>('completed_at') * 1000,
      isUtc: true,
    );
    final completedSessionId = completed.read<String>('id');
    final latestConfirmed = (await getSnapshots())
        .where((snapshot) => _isAutomaticRecovery(snapshot.type))
        .firstOrNull;
    if (latestConfirmed != null &&
        _snapshotCoversImport(
          snapshot: latestConfirmed,
          importSessionId: completedSessionId,
          completedAt: completedAt,
        )) {
      final path = latestConfirmed.filePath;
      if (path != null) {
        try {
          await _verifySnapshotFile(
            File(path),
            expectedAccounts: latestConfirmed.accountsCount,
            expectedWishes: latestConfirmed.wishesCount,
          );
          await _applySnapshotRetention();
          return null;
        } catch (_) {
          // A database row is not a recovery point unless its file still
          // exists, passes integrity, and contains the recorded row counts.
          await deleteSnapshot(latestConfirmed.id);
        }
      } else {
        await deleteSnapshot(latestConfirmed.id);
      }
    }

    await _db.verifyCommittedState();
    await _db.checkpointWal();
    return createSnapshot(
      type: BackupType.afterImport,
      note: 'Verified recovery point after successful HoYoverse import',
    );
  }

  @override
  Future<void> restoreSnapshot(String snapshotId) async {
    final entry = await _db.backupDao.getSnapshot(snapshotId);
    if (entry == null) throw StateError('Snapshot not found: $snapshotId');
    final path = entry.filePath;
    if (path == null || path.trim().isEmpty) {
      throw StateError(
        'This legacy snapshot has no SQLite file and cannot be restored.',
      );
    }

    final source = File(path);
    await _verifySnapshotFile(source);

    // A real recovery point is made before any destructive restore operation.
    await createSnapshot(
      type: BackupType.beforeRestore,
      note: 'Automatic safety copy before restoring $snapshotId',
    );

    await _restoreFromSqlite(source);
    await _verifyMainDatabase();
  }

  @override
  Future<void> deleteSnapshot(String snapshotId) async {
    final entry = await _db.backupDao.getSnapshot(snapshotId);
    final filePath = entry?.filePath;
    if (filePath != null && filePath.isNotEmpty) {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    }
    await _db.backupDao.deleteSnapshot(snapshotId);
  }

  @override
  Future<String> exportBackupJson() async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _contentTables) {
      final rows = await _db.customSelect('SELECT * FROM $table').get();
      tables[table] = rows.map((row) => row.data).toList(growable: false);
    }

    final map = <String, Object?>{
      'format': _formatName,
      'version': _formatVersion,
      'schemaVersion': _db.schemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'appVersion': '1.0.1',
      'tables': tables,
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  @override
  Future<bool> importBackupJson(String jsonContent) async {
    try {
      final decoded = jsonDecode(jsonContent);
      if (decoded is! Map<String, dynamic> ||
          decoded['format'] != _formatName ||
          decoded['version'] != _formatVersion ||
          decoded['schemaVersion'] is! int ||
          decoded['schemaVersion'] != _db.schemaVersion ||
          decoded['tables'] is! Map<String, dynamic>) {
        return false;
      }

      final rawTables = decoded['tables'] as Map<String, dynamic>;
      for (final table in _contentTables) {
        if (rawTables[table] is! List) return false;
      }

      await createSnapshot(
        type: BackupType.beforeRestore,
        note: 'Automatic safety copy before importing a full archive',
      );

      await _db.transaction(() async {
        for (final table in _deleteOrder) {
          await _db.customStatement('DELETE FROM $table');
        }
        for (final table in _contentTables) {
          final rows = (rawTables[table] as List?) ?? const [];
          for (final rawRow in rows) {
            if (rawRow is! Map) {
              throw const BackupFormatException(
                'A backup table contains a malformed row.',
              );
            }
            final row = Map<String, dynamic>.from(rawRow);
            if (row.isEmpty) continue;
            final columns = row.keys.toList(growable: false);
            if (columns.any((name) => !_isSafeIdentifier(name))) {
              throw const BackupFormatException(
                'A backup contains an invalid column name.',
              );
            }
            final placeholders = List.filled(columns.length, '?').join(', ');
            await _db.customStatement(
              'INSERT INTO $table (${columns.join(', ')}) VALUES ($placeholders)',
              columns.map((column) => row[column]).toList(growable: false),
            );
          }
        }
      });
      await _verifyMainDatabase();
      return true;
    } on FormatException {
      return false;
    } on BackupFormatException {
      return false;
    }
  }

  Future<void> _writeConsistentSnapshot(
    File destination, {
    required int expectedAccounts,
    required int expectedWishes,
  }) async {
    if (await destination.exists()) await destination.delete();
    final escapedPath = destination.path.replaceAll("'", "''");
    await _db.customStatement("VACUUM INTO '$escapedPath'");
    await _verifySnapshotFile(
      destination,
      expectedAccounts: expectedAccounts,
      expectedWishes: expectedWishes,
    );
  }

  Future<void> _verifySnapshotFile(
    File file, {
    int? expectedAccounts,
    int? expectedWishes,
  }) async {
    if (!await file.exists() || await file.length() < 100) {
      throw StateError('The SQLite snapshot was not created correctly.');
    }
    final alias = 'verify_snapshot';
    final escapedPath = file.path.replaceAll("'", "''");
    await _db.customStatement("ATTACH DATABASE '$escapedPath' AS $alias");
    try {
      final result = await _db
          .customSelect('PRAGMA $alias.integrity_check')
          .get();
      final value = result.isEmpty
          ? null
          : result.first.data.values.firstOrNull;
      if (value != 'ok') {
        throw StateError('SQLite integrity check failed: $value');
      }
      if (expectedAccounts != null) {
        final accounts = await _db
            .customSelect('SELECT COUNT(*) AS count FROM $alias.accounts')
            .getSingle();
        if (accounts.read<int>('count') != expectedAccounts) {
          throw StateError(
            'SQLite snapshot account count does not match its manifest.',
          );
        }
      }
      if (expectedWishes != null) {
        final wishes = await _db
            .customSelect('SELECT COUNT(*) AS count FROM $alias.wishes')
            .getSingle();
        if (wishes.read<int>('count') != expectedWishes) {
          throw StateError(
            'SQLite snapshot wish count does not match its manifest.',
          );
        }
      }
    } finally {
      await _db.customStatement('DETACH DATABASE $alias');
    }
  }

  Future<void> _verifyMainDatabase() async {
    final result = await _db.customSelect('PRAGMA integrity_check').get();
    final value = result.isEmpty ? null : result.first.data.values.firstOrNull;
    if (value != 'ok') {
      throw StateError('Restored SQLite integrity check failed: $value');
    }
  }

  Future<void> _restoreFromSqlite(File source) async {
    const alias = 'restore_snapshot';
    final escapedPath = source.path.replaceAll("'", "''");
    await _db.customStatement("ATTACH DATABASE '$escapedPath' AS $alias");
    try {
      final tablesToRestore = <String, List<String>>{};
      for (final table in _contentTables) {
        final mainColumns = await _columnNames('main', table);
        final sourceColumns = await _columnNames(alias, table);
        final missing = mainColumns.toSet().difference(sourceColumns.toSet());
        final allowedMissing = table == 'planner_targets'
            ? {'canonical_item_id', 'banner_instance_id'}
            : <String>{};
        if (sourceColumns.isEmpty ||
            !mainColumns.toSet().containsAll(sourceColumns) ||
            !allowedMissing.containsAll(missing)) {
          throw StateError('Snapshot schema is incompatible for table $table.');
        }
        tablesToRestore[table] = sourceColumns;
      }

      await _db.transaction(() async {
        for (final table in _deleteOrder) {
          await _db.customStatement('DELETE FROM $table');
        }
        for (final entry in tablesToRestore.entries) {
          final table = entry.key;
          final columns = entry.value.join(', ');
          await _db.customStatement(
            'INSERT INTO main.$table ($columns) SELECT $columns FROM $alias.$table',
          );
        }
      });
    } finally {
      await _db.customStatement('DETACH DATABASE $alias');
    }
  }

  Future<List<String>> _columnNames(String database, String table) async {
    final rows = await _db
        .customSelect('PRAGMA $database.table_info($table)')
        .get();
    return rows.map((row) => row.read<String>('name')).toList(growable: false);
  }

  Future<void> _applySnapshotRetention() async {
    final entries = await _db.backupDao.getSnapshots();
    final automatic = entries
        .where((entry) => _isAutomaticRecovery(entry.toDomain().type))
        .toList(growable: false);
    final keepIds = <String>{};
    if (automatic.isNotEmpty) {
      final newest = automatic.first;
      keepIds.add(newest.id);
      final byId = {for (final entry in automatic) entry.id: entry};
      final secondaryId =
          [
            _sessionBaselineId,
            _priorRecoveryId,
            ...automatic.skip(1).map((entry) => entry.id),
          ].whereType<String>().firstWhere(
            (id) => id != newest.id && byId.containsKey(id),
            orElse: () => '',
          );
      if (secondaryId.isNotEmpty) keepIds.add(secondaryId);

      // On the first-ever import there is no previous application session.
      // The first confirmed recovery point becomes the stable session baseline
      // so further syncs during this run replace only the current slot.
      _sessionBaselineId ??= newest.id;
    }

    final settings = await _db.settingsDao.getSettings();
    final configuredManualLimit = settings?.maxManualSnapshots ?? 10;
    final manual = entries.where(
      (entry) => entry.toDomain().type == BackupType.manual,
    );
    keepIds.addAll(
      (configuredManualLimit <= 0
              ? manual
              : manual.take(configuredManualLimit.clamp(1, 100)))
          .map((entry) => entry.id),
    );

    final managed = entries.where((entry) {
      final type = entry.toDomain().type;
      return _isAutomaticRecovery(type) || type == BackupType.manual;
    });
    for (final old in managed.where((entry) => !keepIds.contains(entry.id))) {
      final path = old.filePath;
      if (path != null) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
      await _db.backupDao.deleteSnapshot(old.id);
    }
  }

  Future<void> _initializeSessionRecoverySlots() async {
    if (_sessionRecoveryInitialized) return;
    final automatic = (await _db.backupDao.getSnapshots())
        .where((entry) => _isAutomaticRecovery(entry.toDomain().type))
        .take(2)
        .toList(growable: false);
    _sessionBaselineId = automatic.firstOrNull?.id;
    _priorRecoveryId = automatic.length > 1 ? automatic[1].id : null;
    _sessionRecoveryInitialized = true;
  }

  bool _isAutomaticRecovery(BackupType type) => switch (type) {
    BackupType.autoSnapshot ||
    BackupType.beforeImport ||
    BackupType.afterImport ||
    BackupType.beforeRestore => true,
    BackupType.manual || BackupType.cloud => false,
  };

  bool _snapshotCoversImport({
    required BackupRecord snapshot,
    required String importSessionId,
    required DateTime completedAt,
  }) {
    final snapshotMicros = _numericSuffix(snapshot.id);
    final sessionSuffix = _numericSuffix(importSessionId);
    if (snapshotMicros != null && sessionSuffix != null) {
      final sessionMicros = importSessionId.startsWith('import_session_')
          ? sessionSuffix * 1000
          : sessionSuffix;
      return snapshotMicros >= sessionMicros;
    }
    return !snapshot.timestamp.toUtc().isBefore(completedAt);
  }

  int? _numericSuffix(String value) {
    final separator = value.lastIndexOf('_');
    if (separator < 0 || separator == value.length - 1) return null;
    return int.tryParse(value.substring(separator + 1));
  }

  bool _isSafeIdentifier(String value) =>
      RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(value);
}
