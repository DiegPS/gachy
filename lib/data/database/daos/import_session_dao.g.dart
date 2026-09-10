// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_session_dao.dart';

// ignore_for_file: type=lint
mixin _$ImportSessionDaoMixin on DatabaseAccessor<AppDatabase> {
  $ImportSessionsTableTable get importSessionsTable =>
      attachedDatabase.importSessionsTable;
  ImportSessionDaoManager get managers => ImportSessionDaoManager(this);
}

class ImportSessionDaoManager {
  final _$ImportSessionDaoMixin _db;
  ImportSessionDaoManager(this._db);
  $$ImportSessionsTableTableTableManager get importSessionsTable =>
      $$ImportSessionsTableTableTableManager(
        _db.attachedDatabase,
        _db.importSessionsTable,
      );
}
