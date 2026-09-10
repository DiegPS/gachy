import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/ui/components/app_button.dart';
import 'package:wish_tracker/domain/models/cancellation_token.dart';
import 'package:wish_tracker/domain/models/game_detection_result.dart';
import 'package:wish_tracker/domain/models/import_progress.dart';
import 'package:wish_tracker/domain/models/import_result.dart';
import 'package:wish_tracker/domain/services/local_game_bridge.dart';
import 'package:wish_tracker/features/import/presentation/import_dialog.dart';
import 'package:wish_tracker/features/import/providers/import_state_provider.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';

class MockLocalGameBridge implements LocalGameBridge {
  GameDetectionResult mockStatus = const GameDetectionResult(
    isGameRunning: true,
    processName: 'GenshinImpact.exe',
    pid: 1234,
    isLogFound: true,
    isCacheFound: true,
    isWishHistoryAvailable: true,
  );

  ImportResult mockResult = const ImportResult(
    detected: 42,
    inserted: 12,
    duplicates: 30,
    conflicts: 0,
  );

  Completer<ImportResult>? importCompleter;
  LocalImportIntent? lastIntent;

  @override
  Future<GameDetectionResult> checkGameStatus() async {
    return mockStatus;
  }

  @override
  Future<ImportResult> importWishes({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    CancellationToken? cancellationToken,
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  }) async {
    lastIntent = intent;
    onProgress?.call(
      const ImportProgress(
        stage: 'downloading',
        message: 'Downloading Character Event (Page 1)...',
        progressFraction: 0.5,
        itemsFetched: 20,
      ),
    );
    if (importCompleter != null) {
      return importCompleter!.future;
    }
    return mockResult;
  }
}

void main() {
  testWidgets(
    'ImportDialog displays detection status and triggers import successfully',
    (tester) async {
      final mockBridge = MockLocalGameBridge();
      bool importSuccessCalled = false;
      bool navigateToHistoryCalled = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [localGameBridgeProvider.overrideWithValue(mockBridge)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ImportDialog(
                onImportSuccess: () {
                  importSuccessCalled = true;
                },
                onNavigateToHistory: () {
                  navigateToHistoryCalled = true;
                },
              ),
            ),
          ),
        ),
      );

      // Initial pump & settle to run checkGameStatus
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify detection rows are visible
      expect(find.text('Game client detection'), findsOneWidget);
      expect(find.text('Genshin Impact installation detected'), findsOneWidget);
      expect(find.text('Game running (GenshinImpact.exe)'), findsOneWidget);
      expect(find.text('Wish History cache is ready'), findsOneWidget);

      // Verify Import Wishes button is present
      final importButton = find.text('Import wishes');
      expect(importButton, findsOneWidget);

      // Tap Import Wishes
      await tester.tap(importButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify success view
      expect(find.text('Import completed successfully'), findsOneWidget);
      expect(find.text('42 wishes'), findsOneWidget);
      expect(find.text('+12 new'), findsOneWidget);
      expect(find.text('30 duplicates'), findsOneWidget);

      // Tap View in History
      final viewHistoryButton = find.text('View in History');
      expect(viewHistoryButton, findsOneWidget);
      await tester.tap(viewHistoryButton);
      await tester.pumpAndSettle();

      expect(importSuccessCalled, isTrue);
      expect(navigateToHistoryCalled, isTrue);
    },
  );

  testWidgets('Import Wishes button is disabled when cache is not ready', (
    tester,
  ) async {
    final mockBridge = MockLocalGameBridge();
    mockBridge.mockStatus = const GameDetectionResult(
      isGameRunning: false,
      isLogFound: true,
      isCacheFound: false,
      isWishHistoryAvailable: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [localGameBridgeProvider.overrideWithValue(mockBridge)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ImportDialog(onImportSuccess: () {})),
        ),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    // Verify cache is not ready
    expect(find.text('Wish History cache is not ready'), findsOneWidget);
    expect(find.text('Refresh the Wish History cache'), findsOneWidget);

    // Import Wishes button should be disabled
    final importButton = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Import wishes'),
    );
    expect(importButton.onPressed, isNull);
  });

  testWidgets(
    'add-account mode explains the steps and uses newest account intent',
    (tester) async {
      final mockBridge = MockLocalGameBridge();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [localGameBridgeProvider.overrideWithValue(mockBridge)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ImportDialog(
                mode: ImportDialogMode.addAccount,
                onImportSuccess: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Prepare the account you want to add'), findsOneWidget);
      expect(find.text('Detect and add account'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Detect and add account'));
      await tester.pumpAndSettle();

      expect(mockBridge.lastIntent, LocalImportIntent.addOrReconnectAccount);
    },
  );

  testWidgets(
    'Cancel button appears and aborts import during importing state',
    (tester) async {
      final mockBridge = MockLocalGameBridge();
      mockBridge.importCompleter = Completer<ImportResult>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [localGameBridgeProvider.overrideWithValue(mockBridge)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: ImportDialog(onImportSuccess: () {})),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      // Tap Import Wishes to enter importing state
      await tester.tap(find.text('Import wishes'));
      await tester.pump();

      // In importing state, step indicators and cancel button must appear
      expect(find.text('Import in progress'), findsOneWidget);
      expect(find.text('Cancel import'), findsOneWidget);
      expect(find.text('Read local cache and session'), findsOneWidget);
      expect(find.text('Connect to HoYoverse'), findsOneWidget);

      // Tap Cancel Import
      await tester.tap(find.text('Cancel import'));
      await tester.pumpAndSettle();

      // Should return back to detection view gracefully
      expect(find.text('Game client detection'), findsOneWidget);
      expect(find.text('Import wishes'), findsOneWidget);
    },
  );
}
