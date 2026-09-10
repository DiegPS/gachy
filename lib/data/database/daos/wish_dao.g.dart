// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wish_dao.dart';

// ignore_for_file: type=lint
mixin _$WishDaoMixin on DatabaseAccessor<AppDatabase> {
  $WishesTableTable get wishesTable => attachedDatabase.wishesTable;
  WishDaoManager get managers => WishDaoManager(this);
}

class WishDaoManager {
  final _$WishDaoMixin _db;
  WishDaoManager(this._db);
  $$WishesTableTableTableManager get wishesTable =>
      $$WishesTableTableTableManager(_db.attachedDatabase, _db.wishesTable);
}
