import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../core/constants/brand_strings.dart';
import '../domain/models/app_settings.dart';
import '../features/backup/providers/backup_provider.dart';
import '../features/settings/providers/settings_provider.dart';
import '../ui/layout/app_shell.dart';
import '../ui/theme/app_theme.dart';
import '../l10n/generated/app_localizations.dart';
import '../data/metadata/visual_metadata_service.dart';

class GachyApp extends ConsumerWidget {
  const GachyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    // Keep the recovery service alive from application startup so automatic
    // snapshots do not depend on the user opening the Backup screen first.
    ref.watch(backupProvider);
    ref.watch(visualIndexRefreshProvider);
    final preference = settings.themePreference;
    final themeMode = switch (preference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.dark => ThemeMode.dark,
      AppThemePreference.light => ThemeMode.light,
    };

    return MaterialApp(
      title: BrandStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      // `null` lets Flutter match the Windows language against the supported
      // locales (any Spanish variant -> es, everything else -> en).
      locale: settings.language == AppLanguage.system
          ? null
          : Locale(settings.language.code),
      localeResolutionCallback: (deviceLocale, supported) =>
          deviceLocale?.languageCode == 'es'
          ? const Locale('es')
          : const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => _ThemeBoundary(
        brightness: Theme.of(context).brightness,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const AppShell(),
    );
  }
}

class _ThemeBoundary extends StatefulWidget {
  final Brightness brightness;
  final Widget child;

  const _ThemeBoundary({required this.brightness, required this.child});

  @override
  State<_ThemeBoundary> createState() => _ThemeBoundaryState();
}

class _ThemeBoundaryState extends State<_ThemeBoundary> {
  Brightness? _appliedWindowBrightness;

  @override
  Widget build(BuildContext context) {
    if (_appliedWindowBrightness != widget.brightness) {
      _appliedWindowBrightness = widget.brightness;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!Platform.isWindows) return;
        try {
          await windowManager.setBrightness(widget.brightness);
        } catch (_) {
          // Widget tests and headless runners have no native window channel.
        }
      });
    }
    return widget.child;
  }
}
