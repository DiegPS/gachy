// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ugc_record_dao.dart';

// ignore_for_file: type=lint
mixin _$UgcRecordDaoMixin on DatabaseAccessor<AppDatabase> {
  $UgcRecordsTableTable get ugcRecordsTable => attachedDatabase.ugcRecordsTable;
  UgcRecordDaoManager get managers => UgcRecordDaoManager(this);
}

class UgcRecordDaoManager {
  final _$UgcRecordDaoMixin _db;
  UgcRecordDaoManager(this._db);
  $$UgcRecordsTableTableTableManager get ugcRecordsTable =>
      $$UgcRecordsTableTableTableManager(
        _db.attachedDatabase,
        _db.ugcRecordsTable,
      );
}
