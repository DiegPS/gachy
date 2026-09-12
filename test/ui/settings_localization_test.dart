import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/database_provider.dart';

import '../support/fixture_repository_bundle.dart';

import 'package:gachy/features/settings/presentation/settings_screen.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/ui/theme/app_theme.dart';

void main() {
  testWidgets('Settings renders release-critical controls in Spanish', (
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
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ajustes de la aplicación'), findsOneWidget);
    expect(find.text('Tema de la interfaz'), findsOneWidget);
    expect(find.text('Vaciar caché de imágenes'), findsOneWidget);
    expect(find.text('Índice de recursos visuales'), findsOneWidget);
    expect(find.text('Punto de recuperación manual'), findsOneWidget);
    expect(find.text('Comprobación de integridad de SQLite'), findsOneWidget);
    expect(find.text('Compactar base de datos SQLite'), findsOneWidget);
    expect(find.text('Privacidad local primero'), findsOneWidget);
    expect(find.text('Purge Temporary Cache'), findsNothing);
    expect(tester.takeException(), isNull);

    final licenseTile = find.text('Licencia y código abierto');
    await tester.ensureVisible(licenseTile);
    await tester.tap(licenseTile);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Aplicación complementaria no oficial de Genshin Impact, '
        'Honkai: Star Rail y Zenless Zone Zero. '
        'No está afiliada ni respaldada por HoYoverse.',
      ),
      findsOneWidget,
    );
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
