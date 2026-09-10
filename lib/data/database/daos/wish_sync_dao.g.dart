// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wish_sync_dao.dart';

// ignore_for_file: type=lint
mixin _$WishSyncDaoMixin on DatabaseAccessor<AppDatabase> {
  $AccountsTableTable get accountsTable => attachedDatabase.accountsTable;
  $WishSyncCheckpointsTableTable get wishSyncCheckpointsTable =>
      attachedDatabase.wishSyncCheckpointsTable;
  $WishSyncManifestTableTable get wishSyncManifestTable =>
      attachedDatabase.wishSyncManifestTable;
  WishSyncDaoManager get managers => WishSyncDaoManager(this);
}

class WishSyncDaoManager {
  final _$WishSyncDaoMixin _db;
  WishSyncDaoManager(this._db);
  $$AccountsTableTableTableManager get accountsTable =>
      $$AccountsTableTableTableManager(_db.attachedDatabase, _db.accountsTable);
  $$WishSyncCheckpointsTableTableTableManager get wishSyncCheckpointsTable =>
      $$WishSyncCheckpointsTableTableTableManager(
        _db.attachedDatabase,
        _db.wishSyncCheckpointsTable,
      );
  $$WishSyncManifestTableTableTableManager get wishSyncManifestTable =>
      $$WishSyncManifestTableTableTableManager(
        _db.attachedDatabase,
        _db.wishSyncManifestTable,
      );
}
