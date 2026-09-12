import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/app/app.dart';
import 'package:gachy/domain/models/app_settings.dart';
import 'package:gachy/domain/repositories/settings_repository.dart';
import 'package:gachy/features/settings/providers/settings_provider.dart';
import 'package:gachy/ui/theme/app_theme.dart';
import 'package:gachy/ui/theme/color_palette.dart';
import 'package:gachy/ui/components/app_card.dart';
import 'package:gachy/ui/components/app_table.dart';
import 'package:gachy/data/database/database_provider.dart';
import 'package:gachy/ui/tokens/app_typography.dart';

import 'support/fixture_repository_bundle.dart';

class _RecordingSettingsRepository implements SettingsRepository {
  AppSettings value;
  _RecordingSettingsRepository(this.value);

  @override
  Future<AppSettings> getSettings() async => value;

  @override
  Future<void> saveSettings(AppSettings settings) async => value = settings;
}

double _contrast(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = identical(lighter, foreground) ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

BoxDecoration _decorationOf(Widget widget) {
  if (widget is Container) return widget.decoration! as BoxDecoration;
  if (widget is AnimatedContainer) {
    return widget.decoration! as BoxDecoration;
  }
  throw StateError('Expected a decorated container, got ${widget.runtimeType}');
}

void main() {
  testWidgets('Inter variable font files are bundled and applied globally', (
    tester,
  ) async {
    final regular = await rootBundle.load('assets/fonts/Inter-Variable.ttf');
    final italic = await rootBundle.load(
      'assets/fonts/Inter-VariableItalic.ttf',
    );

    expect(regular.lengthInBytes, greaterThan(800000));
    expect(italic.lengthInBytes, greaterThan(800000));
    expect(AppTypography.fontFamily, 'Inter');
    expect(AppTheme.darkTheme.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(AppTheme.lightTheme.textTheme.bodyMedium?.fontFamily, 'Inter');
  });

  test(
    'new settings follow the system and legacy settings remain compatible',
    () {
      expect(const AppSettings().themePreference, AppThemePreference.system);
      expect(
        AppSettings.fromJson({'isDarkMode': true}).themePreference,
        AppThemePreference.dark,
      );
      expect(
        AppSettings.fromJson({'isDarkMode': false}).themePreference,
        AppThemePreference.light,
      );
    },
  );

  test('both palettes meet normal-text contrast against their cards', () {
    for (final colors in [AppColorTokens.dark, AppColorTokens.light]) {
      expect(
        _contrast(colors.textPrimary, colors.surfaceCard),
        greaterThan(4.5),
      );
      expect(
        _contrast(colors.textSecondary, colors.surfaceCard),
        greaterThan(4.5),
      );
      expect(_contrast(colors.textMuted, colors.surfaceCard), greaterThan(4.5));
    }
  });

  testWidgets('app exposes system, dark, and light modes reactively', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _RecordingSettingsRepository(const AppSettings());
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
        settingsRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GachyApp()),
    );
    await tester.pump();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    expect(repository.value.themePreference, AppThemePreference.light);
    expect(AppTheme.lightTheme.brightness, Brightness.light);

    await container
        .read(settingsProvider.notifier)
        .setThemePreference(AppThemePreference.dark);
    await tester.pump();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(AppTheme.darkTheme.brightness, Brightness.dark);

    container.read(settingsProvider.notifier).setLanguage(AppLanguage.spanish);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('es'),
    );
    expect(find.text('Ajustes'), findsOneWidget);
    // The external container owns the time-based providers and must be disposed
    // before Flutter checks that the widget test left no pending timers.
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  });

  testWidgets('cards and tables never retain colors from the previous theme', (
    tester,
  ) async {
    final mode = ValueNotifier(ThemeMode.dark);
    addTearDown(mode.dispose);
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: mode,
        builder: (context, value, _) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: value,
          home: Scaffold(
            body: Column(
              children: [
                const AppCard(
                  key: Key('theme_probe_card'),
                  child: Text('Card'),
                ),
                Expanded(
                  child: AppTable(
                    key: const Key('theme_probe_table'),
                    columns: const [AppTableColumn(title: 'Column')],
                    itemCount: 1,
                    rowBuilder: (_, _, _, _) => const Text('Row'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Color cardColor() => _decorationOf(
      tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(const Key('theme_probe_card')),
              matching: find.byType(Container),
            )
            .first,
      ),
    ).color!;
    Color tableColor() => _decorationOf(
      tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(const Key('theme_probe_table')),
              matching: find.byType(Container),
            )
            .first,
      ),
    ).color!;

    for (var cycle = 0; cycle < 4; cycle++) {
      mode.value = ThemeMode.light;
      await tester.pumpAndSettle();
      expect(cardColor(), AppColorTokens.light.surfaceCard);
      expect(tableColor(), AppColorTokens.light.surface);

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();
      expect(cardColor(), AppColorTokens.dark.surfaceCard);
      expect(tableColor(), AppColorTokens.dark.surface);
    }

    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.light;
    mode.value = ThemeMode.system;
    await tester.pumpAndSettle();
    expect(cardColor(), AppColorTokens.light.surfaceCard);
    expect(tableColor(), AppColorTokens.light.surface);

    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    await tester.pumpAndSettle();
    expect(cardColor(), AppColorTokens.dark.surfaceCard);
    expect(tableColor(), AppColorTokens.dark.surface);
  });
}
