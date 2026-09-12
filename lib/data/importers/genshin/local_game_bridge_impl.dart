import 'dart:io';

import '../../../domain/games/hoyo_game_profile.dart';
import '../../../domain/models/cancellation_token.dart';
import '../../../domain/models/game_detection_result.dart';
import '../../../domain/models/import_progress.dart';
import '../../../domain/models/import_result.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/repositories/wish_repository.dart';
import '../../../domain/services/genshin_wish_importer.dart';
import '../../../domain/services/local_game_bridge.dart';
import '../../../platform/windows/process/process_detector.dart';
import '../../database/app_database.dart';
import '../../repositories/drift/drift_backup_repository.dart';
import '../hoyo/hoyo_log_parser.dart';
import 'web_cache_locator.dart';
import 'wish_url_extractor.dart';

class LocalGameBridgeImpl implements LocalGameBridge {
  final AccountRepository accountRepository;
  final WishRepository wishRepository;
  final AppDatabase database;
  final BackupRepository? backupRepository;
  final GenshinWishImporter? customImporter;
  final HoyoGameProfile profile;

  LocalGameBridgeImpl({
    required this.accountRepository,
    required this.wishRepository,
    required this.database,
    this.backupRepository,
    this.customImporter,
    this.profile = HoyoGameProfile.genshin,
  });

  @override
  Future<GameDetectionResult> checkGameStatus() async {
    final processStatus = ProcessDetector.checkGameRunning(
      processNames: profile.processNames,
    );
    final installInfo = await HoyoLogParser.locateAndParse(profile);

    if (installInfo == null) {
      return GameDetectionResult(
        isGameRunning: processStatus.isRunning,
        processName: processStatus.processName,
        pid: processStatus.pid,
        isLogFound: false,
        isCacheFound: false,
        isWishHistoryAvailable: false,
      );
    }

    String? cachePath;
    DateTime? lastCacheModified;
    bool isCacheFound = false;
    bool isWishHistoryAvailable = false;

    try {
      cachePath = await WebCacheLocator.locateData2File(
        installInfo.gameDataDir,
        gameName: profile.displayName,
        historyName: profile.historyName,
      );
      final cacheFile = File(cachePath);
      if (await cacheFile.exists()) {
        isCacheFound = true;
        final stat = await cacheFile.stat();
        lastCacheModified = stat.modified;

        try {
          final authContext = await WishUrlExtractor.extractFromCacheFile(
            cachePath,
            profile: profile,
          );
          isWishHistoryAvailable = authContext.authkey.isNotEmpty;
        } catch (_) {
          isWishHistoryAvailable = false;
        }
      }
    } catch (_) {
      isCacheFound = false;
    }

    return GameDetectionResult(
      isGameRunning: processStatus.isRunning,
      processName: processStatus.processName,
      pid: processStatus.pid,
      isLogFound: true,
      logPath: installInfo.logPath,
      gameDataDir: installInfo.gameDataDir,
      gameDir: installInfo.gameDir,
      isGlobal: installInfo.isGlobal,
      isCacheFound: isCacheFound,
      cachePath: cachePath,
      lastCacheModified: lastCacheModified,
      isWishHistoryAvailable: isWishHistoryAvailable,
    );
  }

  @override
  Future<ImportResult> importWishes({
    void Function(ImportProgress)? onProgress,
    bool fullRescan = false,
    CancellationToken? cancellationToken,
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  }) async {
    final activeAccount = await accountRepository.getActiveAccount();
    final preferredAccount = activeAccount?.gameId == profile.gameId
        ? activeAccount
        : null;
    final importer =
        customImporter ??
        GenshinWishImporter(
          accountRepository: accountRepository,
          wishRepository: wishRepository,
          database: database,
          backupRepository: backupRepository ?? DriftBackupRepository(database),
          profile: profile,
        );

    return importer.execute(
      onProgress: onProgress,
      fullRescan: fullRescan,
      cancellationToken: cancellationToken,
      preferredAccountUid:
          intent == LocalImportIntent.synchronizeSelectedAccount
          ? preferredAccount?.uid
          : null,
      useNewestCacheAccount: intent == LocalImportIntent.addOrReconnectAccount,
      activateResolvedAccount:
          intent == LocalImportIntent.addOrReconnectAccount,
      rejectAccountUid: intent == LocalImportIntent.addOrReconnectAccount
          ? preferredAccount?.uid
          : null,
    );
  }
}
