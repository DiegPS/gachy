import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/database_provider.dart';

import '../support/fixture_repository_bundle.dart';

import 'package:wish_tracker/domain/models/cancellation_token.dart';
import 'package:wish_tracker/domain/models/game_detection_result.dart';
import 'package:wish_tracker/domain/models/import_progress.dart';
import 'package:wish_tracker/domain/models/import_result.dart';
import 'package:wish_tracker/domain/services/local_game_bridge.dart';
import 'package:wish_tracker/features/accounts/presentation/account_switcher_dialog.dart';
import 'package:wish_tracker/features/import/presentation/import_dialog.dart';
import 'package:wish_tracker/features/import/presentation/import_source_dialog.dart';
import 'package:wish_tracker/features/import/providers/import_state_provider.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('import source selector is fully localized in Spanish', (
    tester,
  ) async {
    await tester.pumpWidget(
      _SpanishHarness(onPressed: (context) => ImportSourceDialog.show(context)),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Importar datos'), findsOneWidget);
    expect(find.text('Sincronizar desde Genshin'), findsOneWidget);
    expect(find.text('Importar archivo UIGF'), findsOneWidget);
    expect(find.text('Restaurar archivo completo'), findsOneWidget);
    expect(find.text('Recomendado'), findsOneWidget);
    expect(find.text('Sync from Genshin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'account switcher starts automatic account detection in Spanish',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var addAccountRequested = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            repositoryOverridesProvider.overrideWithValue(
              createFixtureRepositoryBundle(),
            ),
          ],
          child: _SpanishHarness(
            onPressed: (context) => AccountSwitcherDialog.show(
              context,
              onAddAccount: () => addAccountRequested = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(find.text('Cambiar cuenta de Genshin'), findsOneWidget);
      expect(find.text('Añadir perfil de cuenta'), findsOneWidget);

      await tester.tap(find.text('Añadir perfil de cuenta'));
      await tester.pumpAndSettle();

      expect(addAccountRequested, isTrue);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('automatic import explains detection and progress in Spanish', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localGameBridgeProvider.overrideWithValue(
            const _ReadyLocalGameBridge(),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.darkTheme,
          home: const Scaffold(body: ImportDialog(onImportSuccess: _noop)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detección del cliente del juego'), findsOneWidget);
    expect(find.text('La caché del historial está lista'), findsOneWidget);
    expect(find.text('Importar deseos'), findsOneWidget);

    await tester.tap(find.text('Importar deseos'));
    await tester.pumpAndSettle();
    expect(find.text('Importación completada correctamente'), findsOneWidget);
    expect(find.text('Registros totales revisados'), findsOneWidget);
    expect(find.text('Ver en el historial'), findsOneWidget);
    expect(find.text('Import Completed Successfully'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}

class _ReadyLocalGameBridge implements LocalGameBridge {
  const _ReadyLocalGameBridge();

  @override
  Future<GameDetectionResult> checkGameStatus() async {
    return const GameDetectionResult(
      isGameRunning: false,
      isLogFound: true,
      isCacheFound: true,
      isWishHistoryAvailable: true,
    );
  }

  @override
  Future<ImportResult> importWishes({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    CancellationToken? cancellationToken,
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  }) async {
    onProgress?.call(
      const ImportProgress(
        stage: 'downloading',
        currentBannerName: 'Promocional de personaje',
        pagesFetched: 2,
        itemsFetched: 21,
        message: 'This provider text must not leak into localized UI',
      ),
    );
    return const ImportResult(
      detected: 21,
      inserted: 1,
      duplicates: 20,
      pagesFetched: 2,
      incrementalBanners: 1,
    );
  }
}

class _SpanishHarness extends StatelessWidget {
  final Future<Object?> Function(BuildContext context) onPressed;

  const _SpanishHarness({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.darkTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => onPressed(context),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
  }
}
