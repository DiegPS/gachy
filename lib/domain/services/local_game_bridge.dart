import '../models/cancellation_token.dart';
import '../models/game_detection_result.dart';
import '../models/import_progress.dart';
import '../models/import_result.dart';

enum LocalImportIntent {
  /// Refresh the account that is currently selected in Gachy.
  synchronizeSelectedAccount,

  /// Use the newest valid Wish History session and select its detected UID.
  addOrReconnectAccount,
}

abstract interface class LocalGameBridge {
  /// Checks local Windows system for running game process, output_log.txt, and cache
  Future<GameDetectionResult> checkGameStatus();

  /// Runs the full automatic wish import pipeline from local game cache
  Future<ImportResult> importWishes({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    CancellationToken? cancellationToken,
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  });
}
