import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/importers/genshin/gacha_log_client.dart';
import '../../../data/importers/genshin/web_cache_locator.dart';
import '../../../data/importers/genshin/wish_url_extractor.dart';
import '../../../domain/models/import_result.dart';
import '../../../domain/models/import_progress.dart';
import '../../accounts/providers/account_provider.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import 'import_execution_gate.dart';
import 'import_state_provider.dart';

enum BackgroundSyncStatus {
  idle,
  checkingCache,
  syncing,
  success,
  unavailable,
  error,
}

enum BackgroundSyncIssue {
  none,
  cacheMissing,
  credentialExpired,
  credentialInvalid,
  network,
  rateLimited,
  differentAccount,
  backupPending,
  unexpected,
}

class BackgroundSyncState {
  final BackgroundSyncStatus status;
  final String message;
  final ImportResult? result;
  final DateTime? completedAt;
  final BackgroundSyncIssue issue;
  final ImportProgress? progress;

  const BackgroundSyncState({
    this.status = BackgroundSyncStatus.idle,
    this.message = 'Automatic wish sync is ready',
    this.result,
    this.completedAt,
    this.issue = BackgroundSyncIssue.none,
    this.progress,
  });

  bool get isBusy =>
      status == BackgroundSyncStatus.checkingCache ||
      status == BackgroundSyncStatus.syncing;

  BackgroundSyncState copyWith({
    BackgroundSyncStatus? status,
    String? message,
    ImportResult? result,
    DateTime? completedAt,
    BackgroundSyncIssue? issue,
    ImportProgress? progress,
  }) {
    return BackgroundSyncState(
      status: status ?? this.status,
      message: message ?? this.message,
      result: result ?? this.result,
      completedAt: completedAt ?? this.completedAt,
      issue: issue ?? this.issue,
      progress: progress ?? this.progress,
    );
  }
}

class BackgroundSyncNotifier extends Notifier<BackgroundSyncState> {
  bool _launchSyncStarted = false;

  @override
  BackgroundSyncState build() => const BackgroundSyncState();

  Future<void> startLaunchSync() async {
    if (_launchSyncStarted) return;
    _launchSyncStarted = true;
    await syncNow();
  }

  Future<void> syncNow() async {
    if (state.isBusy) return;
    final activeAccount = ref.read(activeAccountProvider);
    final profile = HoyoGameProfile.forGame(
      activeAccount?.gameId ?? HoyoGameProfile.genshin.gameId,
    );
    state = BackgroundSyncState(
      status: BackgroundSyncStatus.checkingCache,
      message: 'Checking the local ${profile.displayName} cache…',
    );

    try {
      final bridge = ref.read(localGameBridgeProvider);
      final detection = await bridge.checkGameStatus();
      if (!ref.mounted) return;
      if (!detection.isReadyForImport) {
        state = BackgroundSyncState(
          status: BackgroundSyncStatus.unavailable,
          message:
              'Open ${profile.historyName} in ${profile.displayName} once to refresh automatic sync',
          issue: BackgroundSyncIssue.cacheMissing,
        );
        return;
      }

      state = BackgroundSyncState(
        status: BackgroundSyncStatus.syncing,
        message: 'Synchronizing latest ${profile.historyName.toLowerCase()}…',
      );
      final result = await ref
          .read(importExecutionGateProvider.notifier)
          .run(
            owner: 'automatic background',
            operation: () => bridge.importWishes(
              onProgress: (progress) {
                if (!ref.mounted) return;
                state = BackgroundSyncState(
                  status: BackgroundSyncStatus.syncing,
                  message: progress.message,
                  progress: progress,
                );
              },
            ),
          );

      if (!ref.mounted) return;
      // Account and wish providers already watch Drift streams, so invalidating
      // them here briefly replaced live data with loading/empty states and made
      // the entire UI flash even when the import inserted nothing.
      if (result.inserted > 0 &&
          !result.synchronizedDifferentAccount &&
          ref.exists(wishHistoryProvider)) {
        await ref.read(wishHistoryProvider.notifier).refreshAfterSync();
        if (!ref.mounted) return;
      }

      final account = result.account?.maskedUid ?? 'unknown UID';
      final pageSummary = result.pagesFetched == 1
          ? '1 page checked'
          : '${result.pagesFetched} pages checked';
      final bannerSummary = _bannerSummary(result, profile);
      final recordNoun = profile.gameId == HoyoGameProfile.genshin.gameId
          ? 'wishes'
          : 'records';
      final syncMessage = result.synchronizedDifferentAccount
          ? '$account synchronized instead of the selected account · $pageSummary$bannerSummary'
          : result.unresolvedHistoricalGaps > 0
          ? '$account · ${result.unresolvedHistoricalGaps} historical gaps need a backup repair'
          : result.inserted > 0
          ? '$account · ${result.inserted} new $recordNoun synchronized · $pageSummary$bannerSummary'
          : result.preservedBeyondRemoteWindow > 0
          ? '$account · Up to date · ${result.preservedBeyondRemoteWindow} older wishes preserved locally · $pageSummary$bannerSummary'
          : '$account · ${profile.historyName} is up to date · $pageSummary$bannerSummary';
      final message = result.backupWarning == null
          ? syncMessage
          : profile.gameId == HoyoGameProfile.genshin.gameId
          ? '$syncMessage · Wishes saved; recovery backup pending automatic retry'
          : '$syncMessage · Records saved; recovery backup pending automatic retry';
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.success,
        message: message,
        result: result,
        completedAt: DateTime.now().toUtc(),
        issue: result.backupWarning != null
            ? BackgroundSyncIssue.backupPending
            : result.synchronizedDifferentAccount
            ? BackgroundSyncIssue.differentAccount
            : BackgroundSyncIssue.none,
      );
    } on ImportAlreadyRunningException catch (error) {
      if (!ref.mounted) return;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.idle,
        message: error.toString(),
      );
    } on AuthkeyExpiredException {
      if (!ref.mounted) return;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.error,
        message:
            'The ${profile.displayName} session expired. Open ${profile.historyName} once, then retry.',
        issue: BackgroundSyncIssue.credentialExpired,
      );
    } on AuthkeyInvalidException {
      if (!ref.mounted) return;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.error,
        message:
            'The cached ${profile.displayName} session is invalid. Open ${profile.historyName} once, then retry.',
        issue: BackgroundSyncIssue.credentialInvalid,
      );
    } on WebCacheNotFoundException {
      if (!ref.mounted) return;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.unavailable,
        message:
            'No ${profile.historyName} cache was found. Open it once inside ${profile.displayName}.',
        issue: BackgroundSyncIssue.cacheMissing,
      );
    } on WishUrlNotFoundException {
      if (!ref.mounted) return;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.unavailable,
        message:
            'No ${profile.historyName} session was found. Open it once inside ${profile.displayName}.',
        issue: BackgroundSyncIssue.cacheMissing,
      );
    } on ImportNetworkException {
      if (!ref.mounted) return;
      state = const BackgroundSyncState(
        status: BackgroundSyncStatus.error,
        message:
            'No connection to HoYoverse. Your saved history remains available.',
        issue: BackgroundSyncIssue.network,
      );
    } on GachaApiException catch (error) {
      if (!ref.mounted) return;
      final rateLimited = error.retcode == -110;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.error,
        message: rateLimited
            ? 'HoYoverse temporarily limited requests. Wait a moment and retry.'
            : 'HoYoverse rejected the request (${error.retcode}). Click to retry.',
        issue: rateLimited
            ? BackgroundSyncIssue.rateLimited
            : BackgroundSyncIssue.unexpected,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = BackgroundSyncState(
        status: BackgroundSyncStatus.error,
        message: _friendlyError(error),
        issue: BackgroundSyncIssue.unexpected,
      );
    }
  }

  String _bannerSummary(ImportResult result, HoyoGameProfile profile) {
    final details = <String>[];
    for (final entry in result.bannerPagesFetched.entries) {
      final inserted = result.bannerInserted[entry.key] ?? 0;
      details.add(
        '${profile.bannerNameFor(entry.key)}: +$inserted / ${entry.value}p',
      );
    }
    return details.isEmpty ? '' : ' · ${details.join(' · ')}';
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    if (message.toLowerCase().contains('expired')) {
      return 'Open the in-game history to refresh the expired session';
    }
    if (message.toLowerCase().contains('network') ||
        message.toLowerCase().contains('connect')) {
      return 'Automatic sync will retry when the network is available';
    }
    return 'Automatic sync needs attention · click to retry';
  }
}

final backgroundSyncProvider =
    NotifierProvider<BackgroundSyncNotifier, BackgroundSyncState>(
      BackgroundSyncNotifier.new,
    );
