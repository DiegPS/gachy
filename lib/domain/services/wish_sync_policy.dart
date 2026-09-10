enum WishSyncMode { incremental, fullRepair }

class WishSyncPlan {
  final WishSyncMode mode;
  final String reason;
  final int requiredKnownOverlap;

  const WishSyncPlan({
    required this.mode,
    required this.reason,
    required this.requiredKnownOverlap,
  });

  bool get isIncremental => mode == WishSyncMode.incremental;
}

class WishSyncPolicy {
  static const Duration fullAuditInterval = Duration(days: 30);
  static const int maximumOverlapEvidence = 20;

  const WishSyncPolicy._();

  static WishSyncPlan plan({
    required bool fullRescanRequested,
    required bool hasCheckpoint,
    required bool remoteWindowWasExhausted,
    required DateTime? lastFullScanAt,
    required bool manifestDigestMatches,
    required int knownManifestCount,
    required int missingLocalWishCount,
    required bool unresolvedGapEvidenceMatches,
    required DateTime now,
  }) {
    String? repairReason;
    if (fullRescanRequested) {
      repairReason = 'Full repair explicitly requested';
    } else if (!hasCheckpoint || knownManifestCount == 0) {
      repairReason = 'No verified synchronization checkpoint exists';
    } else if (!remoteWindowWasExhausted || lastFullScanAt == null) {
      repairReason = 'Remote coverage has not been proven complete';
    } else if (!manifestDigestMatches) {
      repairReason = 'Stored synchronization manifest failed validation';
    } else if (missingLocalWishCount > 0 && !unresolvedGapEvidenceMatches) {
      repairReason =
          '$missingLocalWishCount locally missing wishes require repair';
    } else if (now.toUtc().difference(lastFullScanAt.toUtc()) >=
        fullAuditInterval) {
      repairReason = 'Periodic full integrity audit is due';
    }

    if (repairReason != null) {
      return WishSyncPlan(
        mode: WishSyncMode.fullRepair,
        reason: repairReason,
        requiredKnownOverlap: 0,
      );
    }

    return WishSyncPlan(
      mode: WishSyncMode.incremental,
      reason: 'Verified checkpoint and manifest are healthy',
      requiredKnownOverlap: knownManifestCount < maximumOverlapEvidence
          ? knownManifestCount
          : maximumOverlapEvidence,
    );
  }
}
