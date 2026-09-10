// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_dao.dart';

// ignore_for_file: type=lint
mixin _$BackupDaoMixin on DatabaseAccessor<AppDatabase> {
  $BackupRecordsTableTable get backupRecordsTable =>
      attachedDatabase.backupRecordsTable;
  BackupDaoManager get managers => BackupDaoManager(this);
}

class BackupDaoManager {
  final _$BackupDaoMixin _db;
  BackupDaoManager(this._db);
  $$BackupRecordsTableTableTableManager get backupRecordsTable =>
      $$BackupRecordsTableTableTableManager(
        _db.attachedDatabase,
        _db.backupRecordsTable,
      );
}
