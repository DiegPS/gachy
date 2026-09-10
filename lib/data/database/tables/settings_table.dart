import 'package:drift/drift.dart';

@DataClassName('SettingsEntry')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get id => text().withDefault(const Constant('global'))();

  BoolColumn get isDarkMode => boolean().withDefault(const Constant(true))();

  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  /// 'en' or 'es'
  TextColumn get language => text().withDefault(const Constant('en'))();

  TextColumn get customGenshinPath => text().nullable()();

  BoolColumn get isAutoBackupEnabled =>
      boolean().withDefault(const Constant(true))();

  IntColumn get maxAutomaticSnapshots =>
      integer().withDefault(const Constant(10))();

  BoolColumn get isWatchModeEnabled =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get showRadiancePredictions =>
      boolean().withDefault(const Constant(true))();

  BoolColumn get collapseSidebar =>
      boolean().withDefault(const Constant(false))();

  TextColumn get lastActiveAccountId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
