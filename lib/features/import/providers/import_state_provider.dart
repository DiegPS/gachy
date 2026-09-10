import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_provider.dart';
import '../../../data/importers/genshin/local_game_bridge_impl.dart';
import '../../../data/importers/genshin/log_sanitizer.dart';
import '../../../domain/models/cancellation_token.dart';
import '../../../domain/models/game_detection_result.dart';
import '../../../domain/models/import_progress.dart';
import '../../../domain/models/import_result.dart';
import '../../../domain/services/local_game_bridge.dart';
import '../../accounts/providers/account_provider.dart';
import '../../wishes/providers/wish_history_provider.dart';
import 'import_execution_gate.dart';

final localGameBridgeProvider = Provider<LocalGameBridge>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final accountRepo = ref.watch(accountRepositoryProvider);
  final wishRepo = ref.watch(wishRepositoryProvider);

  if (db != null) {
    return LocalGameBridgeImpl(
      accountRepository: accountRepo,
      wishRepository: wishRepo,
      database: db,
    );
  }

  throw StateError('Database must be initialized before using LocalGameBridge');
});

enum ImportStepStatus { idle, checkingStatus, importing, success, error }

enum ImportFailureKind {
  gameStatus,
  accountIdentity,
  accountMismatch,
  expiredSession,
  invalidSession,
  cacheMissing,
  rateLimited,
  other,
}

class ImportUiState {
  final ImportStepStatus status;
  final GameDetectionResult? detectionResult;
  final ImportProgress? currentProgress;
  final ImportResult? result;
  final String? errorMessage;
  final String? errorDetails;
  final ImportFailureKind? errorKind;
  final bool fullRescan;
  final LocalImportIntent intent;

  const ImportUiState({
    this.status = ImportStepStatus.idle,
    this.detectionResult,
    this.currentProgress,
    this.result,
    this.errorMessage,
    this.errorDetails,
    this.errorKind,
    this.fullRescan = false,
    this.intent = LocalImportIntent.synchronizeSelectedAccount,
  });

  bool get isImporting => status == ImportStepStatus.importing;
  bool get isCheckingStatus => status == ImportStepStatus.checkingStatus;
  bool get isSuccess => status == ImportStepStatus.success;
  bool get isError => status == ImportStepStatus.error;

  ImportUiState copyWith({
    ImportStepStatus? status,
    GameDetectionResult? detectionResult,
    ImportProgress? currentProgress,
    ImportResult? result,
    String? errorMessage,
    String? errorDetails,
    ImportFailureKind? errorKind,
    bool? fullRescan,
    LocalImportIntent? intent,
  }) {
    return ImportUiState(
      status: status ?? this.status,
      detectionResult: detectionResult ?? this.detectionResult,
      currentProgress: currentProgress ?? this.currentProgress,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
      errorDetails: errorDetails ?? this.errorDetails,
      errorKind: errorKind ?? this.errorKind,
      fullRescan: fullRescan ?? this.fullRescan,
      intent: intent ?? this.intent,
    );
  }
}

class ImportStateNotifier extends Notifier<ImportUiState> {
  CancellationToken? _cancellationToken;

  @override
  ImportUiState build() {
    return const ImportUiState();
  }

  void setFullRescan(bool value) {
    state = state.copyWith(fullRescan: value);
  }

  Future<void> checkGameStatus() async {
    state = state.copyWith(status: ImportStepStatus.checkingStatus);
    try {
      final bridge = ref.read(localGameBridgeProvider);
      final result = await bridge.checkGameStatus();
      if (!ref.mounted) return;
      state = state.copyWith(
        status: ImportStepStatus.idle,
        detectionResult: result,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: ImportStepStatus.error,
        errorMessage: LogSanitizer.sanitize(e.toString()),
        errorDetails: LogSanitizer.sanitize(e.toString()),
        errorKind: ImportFailureKind.gameStatus,
      );
    }
  }

  Future<void> startImport() async {
    _cancellationToken = CancellationToken();
    state = state.copyWith(
      status: ImportStepStatus.importing,
      errorMessage: null,
      errorDetails: null,
      currentProgress: const ImportProgress(
        stage: 'init',
        message: 'Initializing import pipeline...',
      ),
    );

    try {
      final bridge = ref.read(localGameBridgeProvider);
      final result = await ref
          .read(importExecutionGateProvider.notifier)
          .run(
            owner: 'wish history',
            operation: () => bridge.importWishes(
              fullRescan: state.fullRescan,
              cancellationToken: _cancellationToken,
              intent: state.intent,
              onProgress: (progress) {
                if (!ref.mounted) return;
                state = state.copyWith(currentProgress: progress);
              },
            ),
          );

      if (!ref.mounted) return;
      state = state.copyWith(status: ImportStepStatus.success, result: result);
    } on ImportCancelledException {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: ImportStepStatus.idle,
        currentProgress: null,
        errorMessage: null,
      );
    } catch (e) {
      if (!ref.mounted) return;
      if (_cancellationToken?.isCancelled == true) {
        state = state.copyWith(
          status: ImportStepStatus.idle,
          currentProgress: null,
        );
        return;
      }
      final sanitized = LogSanitizer.sanitize(e.toString());
      state = state.copyWith(
        status: ImportStepStatus.error,
        errorMessage: sanitized.replaceFirst('Exception: ', ''),
        errorDetails: sanitized,
        errorKind: _classifyError(sanitized),
      );
    }
  }

  void cancelImport() {
    _cancellationToken?.cancel();
    state = state.copyWith(
      status: ImportStepStatus.idle,
      currentProgress: null,
    );
  }

  ImportFailureKind _classifyError(String error) {
    if (error.contains('expired') || error.contains('AuthkeyExpired')) {
      return ImportFailureKind.expiredSession;
    }
    if (error.contains('invalid') || error.contains('AuthkeyInvalid')) {
      return ImportFailureKind.invalidSession;
    }
    if (error.contains('WebCacheNotFound') ||
        error.contains('Could not find')) {
      return ImportFailureKind.cacheMissing;
    }
    if (error.contains('could not identify the account')) {
      return ImportFailureKind.accountIdentity;
    }
    if (error.contains('still belongs to the selected account')) {
      return ImportFailureKind.accountIdentity;
    }
    if (error.contains('belongs to another account')) {
      return ImportFailureKind.accountMismatch;
    }
    if (error.contains('rate limit') || error.contains('too frequently')) {
      return ImportFailureKind.rateLimited;
    }
    return ImportFailureKind.other;
  }

  void reset({
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  }) {
    _cancellationToken?.cancel();
    state = ImportUiState(intent: intent);
  }
}

final importStateProvider =
    NotifierProvider<ImportStateNotifier, ImportUiState>(
      ImportStateNotifier.new,
    );
