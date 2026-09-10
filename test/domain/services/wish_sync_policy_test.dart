import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/services/wish_sync_policy.dart';

void main() {
  group('WishSyncPolicy', () {
    final now = DateTime.utc(2026, 9, 9);

    test('uses incremental mode only with complete healthy evidence', () {
      final plan = WishSyncPolicy.plan(
        fullRescanRequested: false,
        hasCheckpoint: true,
        remoteWindowWasExhausted: true,
        lastFullScanAt: now.subtract(const Duration(days: 2)),
        manifestDigestMatches: true,
        knownManifestCount: 80,
        missingLocalWishCount: 0,
        unresolvedGapEvidenceMatches: true,
        now: now,
      );

      expect(plan.mode, WishSyncMode.incremental);
      expect(plan.requiredKnownOverlap, 20);
    });

    test('forces repair when a local manifest wish is missing', () {
      final plan = WishSyncPolicy.plan(
        fullRescanRequested: false,
        hasCheckpoint: true,
        remoteWindowWasExhausted: true,
        lastFullScanAt: now.subtract(const Duration(days: 2)),
        manifestDigestMatches: true,
        knownManifestCount: 80,
        missingLocalWishCount: 1,
        unresolvedGapEvidenceMatches: false,
        now: now,
      );

      expect(plan.mode, WishSyncMode.fullRepair);
      expect(plan.reason, contains('locally missing'));
    });

    test(
      'does not repeat a full scan for the same proven remote-expired gap',
      () {
        final plan = WishSyncPolicy.plan(
          fullRescanRequested: false,
          hasCheckpoint: true,
          remoteWindowWasExhausted: true,
          lastFullScanAt: now.subtract(const Duration(days: 2)),
          manifestDigestMatches: true,
          knownManifestCount: 80,
          missingLocalWishCount: 1,
          unresolvedGapEvidenceMatches: true,
          now: now,
        );

        expect(plan.mode, WishSyncMode.incremental);
      },
    );

    test('forces a periodic full audit after thirty days', () {
      final plan = WishSyncPolicy.plan(
        fullRescanRequested: false,
        hasCheckpoint: true,
        remoteWindowWasExhausted: true,
        lastFullScanAt: now.subtract(const Duration(days: 30)),
        manifestDigestMatches: true,
        knownManifestCount: 80,
        missingLocalWishCount: 0,
        unresolvedGapEvidenceMatches: true,
        now: now,
      );

      expect(plan.mode, WishSyncMode.fullRepair);
      expect(plan.reason, contains('Periodic'));
    });

    test('explicit full rescan always overrides a healthy checkpoint', () {
      final plan = WishSyncPolicy.plan(
        fullRescanRequested: true,
        hasCheckpoint: true,
        remoteWindowWasExhausted: true,
        lastFullScanAt: now,
        manifestDigestMatches: true,
        knownManifestCount: 80,
        missingLocalWishCount: 0,
        unresolvedGapEvidenceMatches: true,
        now: now,
      );

      expect(plan.mode, WishSyncMode.fullRepair);
      expect(plan.reason, contains('explicitly'));
    });
  });
}
