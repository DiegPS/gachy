import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/database_provider.dart';

import '../support/fixture_repository_bundle.dart';

import 'package:wish_tracker/features/backup/presentation/data_backup_screen.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('backup and UIGF release controls render in Spanish', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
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
          home: const Scaffold(body: DataBackupScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administración de datos y respaldos'), findsOneWidget);
    expect(find.text('Motor de base de datos SQLite'), findsOneWidget);
    expect(find.text('Instantáneas locales de SQLite'), findsOneWidget);
    expect(find.text('Formatos estándar y transferencia UIGF'), findsOneWidget);
    expect(find.text('Exportar UIGF 4.2'), findsOneWidget);
    expect(find.text('Importar archivo UIGF'), findsOneWidget);
    expect(find.text('Exportar archivo completo'), findsOneWidget);
    expect(find.text('Restore Full Archive'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
