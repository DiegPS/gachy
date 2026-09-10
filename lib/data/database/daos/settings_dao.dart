import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/settings_table.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [SettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<SettingsEntry?> getSettings() => (select(
    settingsTable,
  )..where((t) => t.id.equals('global'))).getSingleOrNull();

  Stream<SettingsEntry?> watchSettings() => (select(
    settingsTable,
  )..where((t) => t.id.equals('global'))).watchSingleOrNull();

  Future<void> saveSettings(SettingsTableCompanion companion) =>
      into(settingsTable).insertOnConflictUpdate(companion);
}
