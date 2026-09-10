import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../../../data/repositories/drift/drift_settings_repository.dart';
import '../../../data/database/database_provider.dart';
import '../../../core/paths/app_paths.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return repositoryOrOverride(
    database: db,
    override: ref.watch(repositoryOverridesProvider)?.settings,
    persistent: DriftSettingsRepository.new,
  );
});

class SettingsNotifier extends Notifier<AppSettings> {
  late SettingsRepository _repository;

  @override
  AppSettings build() {
    _repository = ref.watch(settingsRepositoryProvider);

    _repository.getSettings().then((s) {
      if (!ref.mounted) return;
      state = s;
    });

    return const AppSettings();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    await _repository.saveSettings(newSettings);
    if (!ref.mounted) return;
    state = newSettings;
  }

  void toggleSidebar() {
    state = state.copyWith(collapseSidebar: !state.collapseSidebar);
    _repository.saveSettings(state);
  }

  void setLanguage(AppLanguage lang) {
    state = state.copyWith(language: lang);
    _repository.saveSettings(state);
  }

  void setDarkMode(bool dark) {
    setThemePreference(
      dark ? AppThemePreference.dark : AppThemePreference.light,
    );
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    state = state.copyWith(themePreference: preference);
    await _repository.saveSettings(state);
  }

  void setAutoBackup(bool enabled) {
    state = state.copyWith(isAutoBackupEnabled: enabled);
    _repository.saveSettings(state);
  }

  void setMaxSnapshots(int max) {
    state = state.copyWith(maxAutomaticSnapshots: max);
    _repository.saveSettings(state);
  }

  void setShowRadiance(bool show) {
    state = state.copyWith(showRadiancePredictions: show);
    _repository.saveSettings(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Resolves the actual dynamic filesystem path to the active SQLite database
final databasePathProvider = FutureProvider<String>((ref) async {
  final file = await AppPaths.databaseFile;
  return file.path;
});

/// Dynamically calculates total SQLite footprint (.db + .db-wal + .db-shm)
final storageFootprintProvider = FutureProvider<int>((ref) async {
  return AppPaths.getDatabaseStorageFootprintBytes();
});

/// Formats bytes into human-readable representation
String formatStorageSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}
