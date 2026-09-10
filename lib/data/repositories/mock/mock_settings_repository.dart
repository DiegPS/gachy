import '../../../domain/models/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../../mock_data.dart';

class MockSettingsRepository implements SettingsRepository {
  AppSettings _settings = MockData.initialSettings;

  @override
  Future<AppSettings> getSettings() async {
    return _settings;
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}
