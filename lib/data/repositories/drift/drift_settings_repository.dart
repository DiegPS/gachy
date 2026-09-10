import '../../../domain/models/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../../database/app_database.dart';
import '../../database/mappers/database_mappers.dart';

class DriftSettingsRepository implements SettingsRepository {
  final AppDatabase _db;

  DriftSettingsRepository(this._db);

  @override
  Future<AppSettings> getSettings() async {
    final entry = await _db.settingsDao.getSettings();
    return entry?.toDomain() ?? const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final existing = await _db.settingsDao.getSettings();
    await _db.settingsDao.saveSettings(
      settings.toCompanion(lastActiveAccountId: existing?.lastActiveAccountId),
    );
  }
}
