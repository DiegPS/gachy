import '../models/backup_record.dart';

abstract interface class CloudBackupProvider {
  Future<void> connect();

  Future<void> disconnect();

  Future<void> uploadBackup(String backupJson, String filename);

  Future<String?> getLatestBackup();

  Future<List<BackupRecord>> listBackups();

  Future<void> deleteBackup(String id);
}
