import '../models/cancellation_token.dart';
import '../models/game_detection_result.dart';
import '../models/import_progress.dart';
import '../models/import_result.dart';

abstract interface class LocalGameBridge {
  /// Checks local Windows system for running game process, output_log.txt, and cache
  Future<GameDetectionResult> checkGameStatus();

  /// Runs the full automatic wish import pipeline from local game cache
  Future<ImportResult> importWishes({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    CancellationToken? cancellationToken,
  });
}
