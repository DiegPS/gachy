import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/app/app.dart';
import 'package:wish_tracker/data/database/database_provider.dart';
import 'package:wish_tracker/domain/models/app_settings.dart';
import 'package:wish_tracker/features/overview/presentation/widgets/first_run_onboarding.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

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
        child: const WishTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/onboarding/wishi_data_flow.png'),
        tester.element(find.byKey(const Key('onboarding-data-flow-image'))),
      );
    });
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(const Key('overview-onboarding')),
      matchesGoldenFile('goldens/wishi_onboarding_dark.png'),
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
            onCreateManual: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Entiende cada deseo. Conserva cada resultado.'),
      findsOneWidget,
    );
    expect(find.text('Encontrar mi historial de Genshin'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
