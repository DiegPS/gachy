import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wish_tracker/app/app.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/database/database_provider.dart';
import 'package:wish_tracker/domain/models/app_settings.dart';
import 'package:wish_tracker/features/import/providers/background_sync_provider.dart';
import 'package:wish_tracker/features/settings/providers/settings_provider.dart';
import 'package:wish_tracker/ui/layout/sidebar.dart';

import '../test/support/fixture_repository_bundle.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final language in AppLanguage.values) {
    testWidgets('generate ${language.code} Microsoft Store screenshots', (
      tester,
    ) async {
      await binding.setSurfaceSize(const Size(1920, 1080));
      addTearDown(() => binding.setSurfaceSize(null));

      final repositories = createFixtureRepositoryBundle();
      final screenshotKey = GlobalKey();
      await repositories.settings.saveSettings(
        AppSettings(
          themePreference: AppThemePreference.dark,
          language: language,
          collapseSidebar: true,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            repositoryOverridesProvider.overrideWithValue(repositories),
            backgroundSyncProvider.overrideWith(_ScreenshotSyncNotifier.new),
            databaseHealthProvider.overrideWith(
              (ref) async => const DatabaseHealthInfo(
                canOpen: true,
                schemaVersion: 11,
                databaseSizeBytes: 248 * 1024,
                accountsCount: 2,
                wishesCount: 2482,
              ),
            ),
            databasePathProvider.overrideWith(
              (ref) async => r'%LOCALAPPDATA%\Wishi\wish_tracker.db',
            ),
            storageFootprintProvider.overrideWith((ref) async => 248 * 1024),
          ],
          child: RepaintBoundary(
            key: screenshotKey,
            child: const WishTrackerApp(),
          ),
        ),
      );
      await _settleArtwork(tester);

      final localeDirectory = language == AppLanguage.english
          ? 'en-US'
          : 'es-MX';
      await _capture(tester, screenshotKey, localeDirectory, '01-overview');

      await _open(tester, Icons.history_edu_outlined);
      await _capture(tester, screenshotKey, localeDirectory, '02-wish-history');

      await _open(tester, Icons.insights_outlined);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -850),
      );
      await _settleArtwork(tester);
      await _capture(tester, screenshotKey, localeDirectory, '03-statistics');

      await _open(tester, Icons.event_note_outlined);
      await _capture(tester, screenshotKey, localeDirectory, '04-planner');

      await _open(tester, Icons.cloud_sync_outlined);
      await _capture(tester, screenshotKey, localeDirectory, '05-data-backup');

      await _open(tester, Icons.settings_outlined);
      await _capture(tester, screenshotKey, localeDirectory, '06-settings');
    });
  }
}

class _ScreenshotSyncNotifier extends BackgroundSyncNotifier {
  @override
  BackgroundSyncState build() => BackgroundSyncState(
    status: BackgroundSyncStatus.success,
    message: 'Synthetic Store screenshot fixture',
    completedAt: DateTime.utc(2026, 9, 10),
  );

  @override
  Future<void> startLaunchSync() async {}

  @override
  Future<void> syncNow() async {}
}

Future<void> _open(WidgetTester tester, IconData icon) async {
  final navigationIcon = find.descendant(
    of: find.byType(DesktopSidebar),
    matching: find.byIcon(icon),
  );
  await tester.tap(navigationIcon);
  await _settleArtwork(tester);
}

Future<void> _settleArtwork(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey screenshotKey,
  String localeDirectory,
  String name,
) async {
  final renderedText = tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(screenshotKey),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data ?? '')
      .join('\n');
  expect(renderedText, isNot(contains(RegExp(r'\b\d{9}\b'))));
  expect(renderedText.toLowerCase(), isNot(contains(r'c:\users\')));
  expect(renderedText.toLowerCase(), isNot(contains('dpahu')));

  final boundary =
      screenshotKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 1);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final bytes = byteData!.buffer.asUint8List();
  final directory = Directory('store_assets/screenshots/$localeDirectory');
  await directory.create(recursive: true);
  await File('${directory.path}/$name.png').writeAsBytes(bytes, flush: true);
}
