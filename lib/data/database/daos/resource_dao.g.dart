// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resource_dao.dart';

// ignore_for_file: type=lint
mixin _$ResourceDaoMixin on DatabaseAccessor<AppDatabase> {
  $ResourcesTableTable get resourcesTable => attachedDatabase.resourcesTable;
  ResourceDaoManager get managers => ResourceDaoManager(this);
}

class ResourceDaoManager {
  final _$ResourceDaoMixin _db;
  ResourceDaoManager(this._db);
  $$ResourcesTableTableTableManager get resourcesTable =>
      $$ResourcesTableTableTableManager(
        _db.attachedDatabase,
        _db.resourcesTable,
      );
}
