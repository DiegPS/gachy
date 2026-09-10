import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/database_provider.dart';

import '../support/fixture_repository_bundle.dart';

import 'package:wish_tracker/features/wishes/presentation/wish_history_screen.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('Wish History and manual entry expose Spanish release controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1000);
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
          home: const Scaffold(
            body: WishHistoryScreen(
              onOpenImport: _noop,
              onSyncFromGenshin: _noop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Historial de deseos'), findsWidgets);
    expect(find.text('Promocional de personaje'), findsOneWidget);
    expect(find.text('Promocional de arma'), findsOneWidget);
    expect(find.text('Buscar objetos, armas o banners…'), findsOneWidget);
    expect(find.text('Solo 5★'), findsOneWidget);
    expect(find.text('Sincronizar desde Genshin'), findsOneWidget);
    expect(find.text('Search items, weapons or banners…'), findsNothing);

    await tester.tap(find.text('Entrada manual'));
    await tester.pumpAndSettle();
    expect(find.text('Entrada manual de deseo'), findsOneWidget);
    expect(find.text('Nombre del objeto'), findsWidgets);
    expect(find.text('Tipo de banner'), findsOneWidget);
    expect(find.text('Añadir deseo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
