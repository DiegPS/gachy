import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/database_provider.dart';

import '../support/fixture_repository_bundle.dart';

import 'package:wish_tracker/features/planner/presentation/planner_screen.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('planner and resource editor expose Spanish release controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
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
          home: const Scaffold(body: PlannerScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Planificador de deseos y recursos'), findsOneWidget);
    expect(find.text('Fuentes de ingresos'), findsOneWidget);
    expect(find.text('Editar recursos'), findsOneWidget);
    expect(find.text('Añadir objetivo'), findsOneWidget);
    expect(find.text('Reservas inmediatas'), findsOneWidget);
    expect(find.text('Cola secuencial de objetivos'), findsOneWidget);

    await tester.tap(find.text('Editar recursos'));
    await tester.pumpAndSettle();
    expect(find.text('Actualizar reservas de recursos'), findsOneWidget);
    expect(find.text('Protogemas (160 = 1 deseo)'), findsOneWidget);
    expect(find.text('Guardar reservas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
