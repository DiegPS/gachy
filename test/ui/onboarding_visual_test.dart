import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/app/app.dart';
import 'package:gachy/data/database/database_provider.dart';
import 'package:gachy/domain/models/app_settings.dart';
import 'package:gachy/features/overview/presentation/widgets/first_run_onboarding.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/ui/theme/app_theme.dart';

import '../support/fixture_repository_bundle.dart';

void main() {
  testWidgets('first-run onboarding matches the approved desktop composition', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repositories = createFixtureRepositoryBundle(empty: true);
    await repositories.settings.saveSettings(
      const AppSettings(themePreference: AppThemePreference.dark),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(repositories),
        ],
        child: const GachyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const Key('overview-onboarding')),
      matchesGoldenFile('goldens/gachy_onboarding_dark.png'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Spanish onboarding is usable in the light theme at 1100x700', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FirstRunOnboarding(
            onSyncFromGenshin: () {},
            onImportUigf: () {},
            onAddAccount: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Convierte tu historial en decisiones claras.'),
      findsOneWidget,
    );
    expect(find.text('Encontrar el historial de mi juego'), findsOneWidget);
    expect(find.byKey(const Key('onboarding-brand-visual')), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary and secondary actions remain separately actionable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var localImports = 0;
    var fileImports = 0;
    var accountsAdded = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FirstRunOnboarding(
            onSyncFromGenshin: () => localImports++,
            onImportUigf: () => fileImports++,
            onAddAccount: () => accountsAdded++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding-primary-action')));
    await tester.tap(find.byKey(const Key('onboarding-import-uigf')));
    await tester.tap(find.byKey(const Key('onboarding-add-account')));

    expect(localImports, 1);
    expect(fileImports, 1);
    expect(accountsAdded, 1);
    expect(tester.takeException(), isNull);
  });
}
