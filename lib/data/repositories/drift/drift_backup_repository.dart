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
  static const int _formatVersion = 2;
  static const String _formatName = 'WishiBackup';
  static const Set<String> _acceptedFormatNames = {
    _formatName,
    'WishTrackerBackup',
  };
  static const Set<String> _optionalSyncTables = {
    'wish_sync_checkpoints',
    'wish_sync_manifest',
  };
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

    await _writeConsistentSnapshot(snapshotFile);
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

    try {
      await _db.backupDao.insertSnapshot(record.toCompanion());
      await _rotateAutomaticSnapshots();
    } catch (_) {
      try {
        await _db.backupDao.deleteSnapshot(record.id);
      } catch (_) {
        // Preserve the original snapshot/rotation failure.
      }
      if (await snapshotFile.exists()) await snapshotFile.delete();
      rethrow;
    }
    return record;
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
      'appVersion': '1.0.0',
      'tables': tables,
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  @override
  Future<bool> importBackupJson(String jsonContent) async {
    try {
      final decoded = jsonDecode(jsonContent);
      if (decoded is! Map<String, dynamic> ||
          !_acceptedFormatNames.contains(decoded['format']) ||
          decoded['version'] != _formatVersion ||
          decoded['schemaVersion'] is! int ||
          (decoded['schemaVersion'] as int) < 8 ||
          (decoded['schemaVersion'] as int) > _db.schemaVersion ||
          decoded['tables'] is! Map<String, dynamic>) {
        return false;
      }

      final rawTables = decoded['tables'] as Map<String, dynamic>;
      for (final table in _contentTables) {
        if (_optionalSyncTables.contains(table) && rawTables[table] == null) {
          continue;
        }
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

  Future<void> _writeConsistentSnapshot(File destination) async {
    if (await destination.exists()) await destination.delete();
    final escapedPath = destination.path.replaceAll("'", "''");
    await _db.customStatement("VACUUM INTO '$escapedPath'");
    await _verifySnapshotFile(destination);
  }

  Future<void> _verifySnapshotFile(File file) async {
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
      final tablesToRestore = <String>[];
      for (final table in _contentTables) {
        final mainColumns = await _columnNames('main', table);
        final sourceColumns = await _columnNames(alias, table);
        if (sourceColumns.isEmpty && _optionalSyncTables.contains(table)) {
          // Snapshots made before schema 9 legitimately lack sync evidence.
          // Restoring the user data and leaving these tables empty is safe: the
          // next direct import performs a conservative full scan once.
          continue;
        }
        if (mainColumns.join('|') != sourceColumns.join('|')) {
          throw StateError('Snapshot schema is incompatible for table $table.');
        }
        tablesToRestore.add(table);
      }

      await _db.transaction(() async {
        for (final table in _deleteOrder) {
          await _db.customStatement('DELETE FROM $table');
        }
        for (final table in tablesToRestore) {
          await _db.customStatement(
            'INSERT INTO main.$table SELECT * FROM $alias.$table',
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

  Future<void> _rotateAutomaticSnapshots() async {
    final settings = await _db.settingsDao.getSettings();
    final maxSnapshots = settings?.maxAutomaticSnapshots ?? 10;
    final automatic = (await _db.backupDao.getSnapshots())
        .where((entry) => entry.type == 'auto_snapshot')
        .skip(maxSnapshots.clamp(1, 100));
    for (final old in automatic) {
      final path = old.filePath;
      if (path != null) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
      await _db.backupDao.deleteSnapshot(old.id);
    }
  }

  bool _isSafeIdentifier(String value) =>
      RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(value);
}
