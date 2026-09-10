// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wish_auth_binding_dao.dart';

// ignore_for_file: type=lint
mixin _$WishAuthBindingDaoMixin on DatabaseAccessor<AppDatabase> {
  $WishAuthBindingsTableTable get wishAuthBindingsTable =>
      attachedDatabase.wishAuthBindingsTable;
  WishAuthBindingDaoManager get managers => WishAuthBindingDaoManager(this);
}

class WishAuthBindingDaoManager {
  final _$WishAuthBindingDaoMixin _db;
  WishAuthBindingDaoManager(this._db);
  $$WishAuthBindingsTableTableTableManager get wishAuthBindingsTable =>
      $$WishAuthBindingsTableTableTableManager(
        _db.attachedDatabase,
        _db.wishAuthBindingsTable,
      );
}
