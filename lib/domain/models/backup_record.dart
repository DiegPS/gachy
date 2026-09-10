enum BackupType {
  autoSnapshot,
  beforeImport,
  afterImport,
  beforeRestore,
  manual,
  cloud;

  String get displayName {
    switch (this) {
      case BackupType.autoSnapshot:
        return 'Auto Snapshot';
      case BackupType.beforeImport:
        return 'Pre-import Snapshot';
      case BackupType.afterImport:
        return 'Confirmed Post-import Backup';
      case BackupType.beforeRestore:
        return 'Pre-restore Safety';
      case BackupType.manual:
        return 'Manual Local Backup';
      case BackupType.cloud:
        return 'Google Drive Cloud';
    }
  }
}

class BackupRecord {
  final String id;
  final DateTime timestamp;
  final BackupType type;
  final int accountsCount;
  final int wishesCount;
  final int fileSizeBytes;
  final String? note;
  final String? filePath;

  const BackupRecord({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.accountsCount,
    required this.wishesCount,
    this.fileSizeBytes = 0,
    this.note,
    this.filePath,
  });

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
