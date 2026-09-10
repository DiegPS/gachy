import '../models/backup_record.dart';

abstract interface class BackupRepository {
  Future<List<BackupRecord>> getSnapshots();

  Future<BackupRecord> createSnapshot({required BackupType type, String? note});

  /// Creates the missing verified recovery point for the latest successful
  /// automatic import, or returns null when it is already covered.
  Future<BackupRecord?> ensurePostImportSnapshot();

  Future<void> restoreSnapshot(String snapshotId);

  Future<void> deleteSnapshot(String snapshotId);

  Future<String> exportBackupJson();

  Future<bool> importBackupJson(String jsonContent);
}
