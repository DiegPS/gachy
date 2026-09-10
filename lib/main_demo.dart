import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'app/app.dart';
import 'app/bootstrap_error_screen.dart';
import 'core/constants/brand_strings.dart';
import 'data/database/app_database.dart';
import 'data/database/demo_database_seeder.dart';
import 'data/database/database_provider.dart';

/// Development-only entrypoint with an isolated demo database.
///
/// Run explicitly with `flutter run -t lib/main_demo.dart`. Store and normal
/// desktop builds always compile `main.dart`, which has no path to fixtures.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (!Platform.isAndroid && !Platform.isIOS && Platform.isWindows) {
      await windowManager.ensureInitialized();
      const windowOptions = WindowOptions(
        size: Size(
          AppConstants.defaultWindowWidth,
          AppConstants.defaultWindowHeight,
        ),
        minimumSize: Size(
          AppConstants.minWindowWidth,
          AppConstants.minWindowHeight,
        ),
        center: true,
        backgroundColor: Colors.transparent,
        skipTaskbar: false,
        titleBarStyle: TitleBarStyle.hidden,
      );
      windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.show();
        await windowManager.focus();
      });
    }
  } catch (_) {
    // Headless development/test environment fallback.
  }

  await _bootstrapDemoApp();
}

Future<void> _bootstrapDemoApp() async {
  try {
    final db = await AppDatabase.createProduction(isDemo: true);
    await db.seedDemoData();
    runApp(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const WishTrackerApp(),
      ),
    );
  } catch (error, stackTrace) {
    runApp(
      BootstrapErrorApp(
        error: error,
        stackTrace: stackTrace,
        onRetry: _bootstrapDemoApp,
      ),
    );
  }
}
