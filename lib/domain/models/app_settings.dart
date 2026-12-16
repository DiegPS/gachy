enum AppLanguage {
  /// Follow the Windows display language (Spanish for any `es-*`, else English).
  system,
  english,
  spanish;

  String get displayName {
    switch (this) {
      case AppLanguage.system:
        return 'Windows';
      case AppLanguage.english:
        return 'English';
      case AppLanguage.spanish:
        return 'Español';
    }
  }

  String get code {
    switch (this) {
      case AppLanguage.system:
        return 'system';
      case AppLanguage.english:
        return 'en';
      case AppLanguage.spanish:
        return 'es';
    }
  }
}

enum AppThemePreference {
  system,
  dark,
  light;

  String get displayName => switch (this) {
    AppThemePreference.system => 'Use Windows setting',
    AppThemePreference.dark => 'Dark',
    AppThemePreference.light => 'Light',
  };
}

class AppSettings {
  final AppThemePreference themePreference;
  bool get isDarkMode => themePreference == AppThemePreference.dark;
  final AppLanguage language;
  final bool isAutoBackupEnabled;
  final int maxManualSnapshots;
  final bool showRadiancePredictions;
  final bool collapseSidebar;

  const AppSettings({
    AppThemePreference themePreference = AppThemePreference.system,
    bool? isDarkMode,
    this.language = AppLanguage.system,
    this.isAutoBackupEnabled = true,
    this.maxManualSnapshots = 10,
    this.showRadiancePredictions = true,
    this.collapseSidebar = false,
  }) : themePreference = isDarkMode == null
           ? themePreference
           : (isDarkMode ? AppThemePreference.dark : AppThemePreference.light);

  AppSettings copyWith({
    bool? isDarkMode,
    AppThemePreference? themePreference,
    AppLanguage? language,
    bool? isAutoBackupEnabled,
    int? maxManualSnapshots,
    bool? showRadiancePredictions,
    bool? collapseSidebar,
  }) {
    return AppSettings(
      themePreference:
          themePreference ??
          (isDarkMode == null
              ? this.themePreference
              : (isDarkMode
                    ? AppThemePreference.dark
                    : AppThemePreference.light)),
      language: language ?? this.language,
      isAutoBackupEnabled: isAutoBackupEnabled ?? this.isAutoBackupEnabled,
      maxManualSnapshots: maxManualSnapshots ?? this.maxManualSnapshots,
      showRadiancePredictions:
          showRadiancePredictions ?? this.showRadiancePredictions,
      collapseSidebar: collapseSidebar ?? this.collapseSidebar,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'themePreference': themePreference.name,
      'language': language.name,
      'isAutoBackupEnabled': isAutoBackupEnabled,
      'maxManualSnapshots': maxManualSnapshots,
      'showRadiancePredictions': showRadiancePredictions,
      'collapseSidebar': collapseSidebar,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themePreference: AppThemePreference.values.firstWhere(
        (mode) => mode.name == json['themePreference'],
        orElse: () => json.containsKey('isDarkMode')
            ? ((json['isDarkMode'] as bool? ?? true)
                  ? AppThemePreference.dark
                  : AppThemePreference.light)
            : AppThemePreference.system,
      ),
      language: AppLanguage.values.firstWhere(
        (l) => l.name == json['language'],
        orElse: () => AppLanguage.system,
      ),
      isAutoBackupEnabled: json['isAutoBackupEnabled'] as bool? ?? true,
      maxManualSnapshots: json['maxManualSnapshots'] as int? ?? 10,
      showRadiancePredictions: json['showRadiancePredictions'] as bool? ?? true,
      collapseSidebar: json['collapseSidebar'] as bool? ?? false,
    );
  }
}
