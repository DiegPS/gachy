// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weapon_fate_dao.dart';

// ignore_for_file: type=lint
mixin _$WeaponFateDaoMixin on DatabaseAccessor<AppDatabase> {
  $WeaponFateStatesTableTable get weaponFateStatesTable =>
      attachedDatabase.weaponFateStatesTable;
  WeaponFateDaoManager get managers => WeaponFateDaoManager(this);
}

class WeaponFateDaoManager {
  final _$WeaponFateDaoMixin _db;
  WeaponFateDaoManager(this._db);
  $$WeaponFateStatesTableTableTableManager get weaponFateStatesTable =>
      $$WeaponFateStatesTableTableTableManager(
        _db.attachedDatabase,
        _db.weaponFateStatesTable,
      );
}
