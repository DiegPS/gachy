class GameDetectionResult {
  final bool isGameRunning;
  final String? processName;
  final int? pid;
  final bool isLogFound;
  final String? logPath;
  final String? gameDataDir;
  final String? gameDir;
  final bool isGlobal;
  final bool isCacheFound;
  final String? cachePath;
  final DateTime? lastCacheModified;
  final bool isWishHistoryAvailable;

  const GameDetectionResult({
    required this.isGameRunning,
    this.processName,
    this.pid,
    required this.isLogFound,
    this.logPath,
    this.gameDataDir,
    this.gameDir,
    this.isGlobal = true,
    required this.isCacheFound,
    this.cachePath,
    this.lastCacheModified,
    required this.isWishHistoryAvailable,
  });

  bool get isReadyForImport => isCacheFound && isWishHistoryAvailable;

  @override
  String toString() =>
      'GameDetectionResult(running: $isGameRunning, log: $isLogFound, cache: $isCacheFound, wishReady: $isWishHistoryAvailable)';
}
