import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'core/constants/brand_strings.dart';
import 'data/database/app_database.dart';
import 'data/database/database_provider.dart';
import 'app/app.dart';
import 'app/bootstrap_error_screen.dart';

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
    // Headless / test environment fallback
  }

  await _bootstrapApp();
}

Future<void> _bootstrapApp() async {
  try {
    // 1. Resolve application paths & open database (Section 3 & 37)
    final db = await AppDatabase.createProduction();

    // 2. Render app with persistent SQLite as its single source of truth.
    // Demonstration fixtures live behind the separate main_demo.dart
    // entrypoint and can never be selected by a production build flag.
    runApp(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const WishTrackerApp(),
      ),
    );
  } catch (error, stackTrace) {
    // 3. Do NOT silently fall back to mocks on persistence failure.
    runApp(
      BootstrapErrorApp(
        error: error,
        stackTrace: stackTrace,
        onRetry: () => _bootstrapApp(),
      ),
    );
  }
}
