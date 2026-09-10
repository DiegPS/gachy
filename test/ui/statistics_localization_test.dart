import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/database_provider.dart';

import '../support/fixture_repository_bundle.dart';

import 'package:wish_tracker/features/statistics/presentation/statistics_screen.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('Statistics bento and insight cards render in Spanish', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.darkTheme,
          home: const Scaffold(body: StatisticsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Estadísticas y análisis de deseos'), findsOneWidget);
    expect(find.text('Pity mediano'), findsOneWidget);
    expect(find.text('Resultados de 50/50'), findsOneWidget);
    expect(find.text('Distribución de pity de 5★'), findsOneWidget);
    expect(find.text('Crónicas y Curiosidades de Teyvat'), findsOneWidget);
    expect(find.text('Tu Némesis 50/50'), findsOneWidget);
    expect(find.text('Rey del Reciclaje'), findsOneWidget);
    expect(find.text('Tu Fiel Aliada'), findsOneWidget);
    expect(find.text('Tu Hora Sagrada'), findsOneWidget);
    expect(find.text('Teyvat Chronicles and Curiosities'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
