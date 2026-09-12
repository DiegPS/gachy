import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/cancellation_token.dart';
import 'package:gachy/domain/models/game_detection_result.dart';
import 'package:gachy/domain/models/import_progress.dart';
import 'package:gachy/domain/models/import_result.dart';
import 'package:gachy/domain/services/local_game_bridge.dart';
import 'package:gachy/features/import/providers/background_sync_provider.dart';
import 'package:gachy/features/import/providers/import_state_provider.dart';
import 'package:gachy/features/wishes/providers/wish_history_provider.dart';
import 'package:gachy/l10n/generated/app_localizations.dart';
import 'package:gachy/ui/layout/title_bar.dart';
import 'package:gachy/ui/theme/app_theme.dart';
import 'package:gachy/data/database/database_provider.dart';
import 'package:gachy/app/app.dart';

import '../../support/fixture_repository_bundle.dart';

class _BackgroundBridge implements LocalGameBridge {
  _BackgroundBridge({
    required this.ready,
    this.inserted = 0,
    this.backupWarning,
  });

  final bool ready;
  final int inserted;
  final String? backupWarning;
  int detectionCalls = 0;
  int importCalls = 0;

  @override
  Future<GameDetectionResult> checkGameStatus() async {
    detectionCalls++;
    return GameDetectionResult(
      isGameRunning: false,
      isLogFound: ready,
      isCacheFound: ready,
      isWishHistoryAvailable: ready,
    );
  }

  @override
  Future<ImportResult> importWishes({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    CancellationToken? cancellationToken,
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  }) async {
    importCalls++;
    onProgress?.call(
      const ImportProgress(
        stage: 'downloading',
        message: 'Synchronizing latest wishes…',
      ),
    );
    return ImportResult(
      inserted: inserted,
      incrementalBanners: 3,
      backupWarning: backupWarning,
    );
  }
}

void main() {
  testWidgets(
    'a clean install keeps onboarding visible and does not auto-import cache',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final bridge = _BackgroundBridge(ready: true, inserted: 61);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            repositoryOverridesProvider.overrideWithValue(
              createFixtureRepositoryBundle(empty: true),
            ),
            localGameBridgeProvider.overrideWithValue(bridge),
          ],
          child: const GachyApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('overview-onboarding')), findsOneWidget);
      expect(find.byKey(const Key('overview-startup-gate')), findsNothing);
      expect(find.text('Your wish history, made useful.'), findsOneWidget);
      expect(bridge.detectionCalls, 0);
      expect(bridge.importCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the onboarding local-import action opens game detection', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bridge = _BackgroundBridge(ready: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(empty: true),
          ),
          localGameBridgeProvider.overrideWithValue(bridge),
        ],
        child: const GachyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find my game history'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a game'), findsOneWidget);
    await tester.tap(find.byKey(const Key('select-game-genshin')));
    await tester.pumpAndSettle();

    expect(find.text('Add a Genshin account'), findsOneWidget);
    expect(find.text('Wish History cache is ready'), findsOneWidget);
    expect(bridge.detectionCalls, 1);
    expect(bridge.importCalls, 0);
    expect(tester.takeException(), isNull);
  });

  test('launch sync runs once and reports imported wishes', () async {
    final bridge = _BackgroundBridge(ready: true, inserted: 4);
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
        localGameBridgeProvider.overrideWithValue(bridge),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(backgroundSyncProvider.notifier);
    await notifier.startLaunchSync();
    await notifier.startLaunchSync();

    final state = container.read(backgroundSyncProvider);
    expect(state.status, BackgroundSyncStatus.success);
    expect(state.message, contains('4 new wishes'));
    expect(bridge.detectionCalls, 1);
    expect(bridge.importCalls, 1);
  });

  test('a valid cache works even when Genshin is closed', () async {
    final bridge = _BackgroundBridge(ready: true);
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
        localGameBridgeProvider.overrideWithValue(bridge),
      ],
    );
    addTearDown(container.dispose);

    await container.read(backgroundSyncProvider.notifier).syncNow();

    expect(
      container.read(backgroundSyncProvider).status,
      BackgroundSyncStatus.success,
    );
    expect(bridge.importCalls, 1);
  });

  test('an up-to-date sync keeps existing wish UI data visible', () async {
    final bridge = _BackgroundBridge(ready: true);
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
        localGameBridgeProvider.overrideWithValue(bridge),
      ],
    );
    addTearDown(container.dispose);

    var allWishesEnteredLoading = false;
    var historyEnteredLoading = false;
    final allWishesSubscription = container.listen(
      allWishesForAccountProvider,
      (_, next) => allWishesEnteredLoading |= next.isLoading,
      fireImmediately: true,
    );
    final historySubscription = container.listen(
      wishHistoryProvider,
      (_, next) => historyEnteredLoading |= next.isLoading,
      fireImmediately: true,
    );
    addTearDown(allWishesSubscription.close);
    addTearDown(historySubscription.close);

    await container.read(allWishesForAccountProvider.future);
    await container.read(wishHistoryProvider.notifier).loadWishes();
    expect(container.read(wishHistoryProvider).wishes, isNotEmpty);
    allWishesEnteredLoading = false;
    historyEnteredLoading = false;

    await container.read(backgroundSyncProvider.notifier).syncNow();
    await Future<void>.delayed(Duration.zero);

    expect(allWishesEnteredLoading, isFalse);
    expect(historyEnteredLoading, isFalse);
    expect(container.read(wishHistoryProvider).wishes, isNotEmpty);
  });

  test(
    'a sync with new wishes refreshes history without a loading flash',
    () async {
      final bridge = _BackgroundBridge(ready: true, inserted: 1);
      final container = ProviderContainer(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
          localGameBridgeProvider.overrideWithValue(bridge),
        ],
      );
      addTearDown(container.dispose);

      var historyEnteredLoading = false;
      final subscription = container.listen(
        wishHistoryProvider,
        (_, next) => historyEnteredLoading |= next.isLoading,
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await container.read(wishHistoryProvider.notifier).loadWishes();
      historyEnteredLoading = false;

      await container.read(backgroundSyncProvider.notifier).syncNow();

      expect(historyEnteredLoading, isFalse);
      expect(container.read(wishHistoryProvider).wishes, isNotEmpty);
    },
  );

  test('missing cache stays silent and explains how to enable sync', () async {
    final bridge = _BackgroundBridge(ready: false);
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
        localGameBridgeProvider.overrideWithValue(bridge),
      ],
    );
    addTearDown(container.dispose);

    await container.read(backgroundSyncProvider.notifier).syncNow();

    final state = container.read(backgroundSyncProvider);
    expect(state.status, BackgroundSyncStatus.unavailable);
    expect(state.message, contains('Open Wish History'));
    expect(bridge.importCalls, 0);
  });

  testWidgets('desktop title bar exposes the concrete launch-sync result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bridge = _BackgroundBridge(ready: true, inserted: 4);
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
        localGameBridgeProvider.overrideWithValue(bridge),
      ],
    );
    addTearDown(container.dispose);
    await container.read(backgroundSyncProvider.notifier).syncNow();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DesktopTitleBar(
              onOpenCommandPalette: () {},
              onOpenImport: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('background-sync-status')), findsOneWidget);
    expect(find.text('+4 wishes'), findsOneWidget);
    expect(bridge.importCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'saved wishes and a pending recovery backup are distinguished in the UI',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final bridge = _BackgroundBridge(
        ready: true,
        inserted: 3,
        backupWarning: 'simulated backup failure',
      );
      final container = ProviderContainer(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
          localGameBridgeProvider.overrideWithValue(bridge),
        ],
      );
      addTearDown(container.dispose);
      await container.read(backgroundSyncProvider.notifier).syncNow();

      final state = container.read(backgroundSyncProvider);
      expect(state.status, BackgroundSyncStatus.success);
      expect(state.issue, BackgroundSyncIssue.backupPending);
      expect(state.message, contains('Wishes saved'));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: DesktopTitleBar(
                onOpenCommandPalette: () {},
                onOpenImport: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Backup pending'), findsOneWidget);
      expect(find.text('+3 wishes'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
