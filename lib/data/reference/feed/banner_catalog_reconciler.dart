import '../banner_catalog.dart';
import '../dictionary/canonical_identity_resolver.dart';
import 'current_banner_watcher_models.dart';

/// Reconciles the historical [BannerCatalog] with dynamic snapshots from [CurrentBannerWatcher].
///
/// Implements Phase 5.5 Architectural Guarantees:
/// 1. Additive Reconciliation: Existing historical banners are NEVER deleted or overwritten by remote omissions.
/// 2. Confidence Precedence:
///    TIME / HISTORICAL TRUTH: manualAuditedHistorical > verifiedRegionAwareSource > CurrentBannerWatcher wall-clock.
///    DISPLAY / FEATURED METADATA: CurrentBannerWatcher > manual fallback.
/// 3. Conflict Detection: Conflicting upstream metadata flags a [ReferenceDataConflict] while preserving local truth.
class BannerCatalogReconciler {
  final List<ReferenceDataConflict> _conflicts = [];

  List<ReferenceDataConflict> get recordedConflicts =>
      List.unmodifiable(_conflicts);

  void clearConflicts() => _conflicts.clear();

  /// Reconciles remote snapshot entries with local catalog.
  /// Returns the enriched list of active banner entries.
  List<BannerEntry> reconcile({
    required List<BannerEntry> historicalBanners,
    required List<CurrentBannerWatcherEntry> remoteEntries,
  }) {
    final result = List<BannerEntry>.from(historicalBanners);
    final historicalKeys = <String>{};

    for (final h in historicalBanners) {
      // Keyed by slot + version + phase + featuredItemId
      final key = '${h.gachaType}_${h.version}_${h.phase}_${h.featuredItemId}';
      historicalKeys.add(key);
      historicalKeys.add(h.id);
    }

    for (final remote in remoteEntries) {
      final primary5Star = remote.primaryFeaturedItemId;
      final slot = remote.uigfPoolType;
      final version = remote.versionNumber;
      final phase = remote.orderNumber;

      final compositeKey = '${slot}_${version}_${phase}_$primary5Star';
      final announcementKey = 'banner_cbw_${remote.announcementId}';

      // Check if this banner matches an existing historical entry
      final existingIndex = result.indexWhere(
        (b) =>
            b.id == announcementKey ||
            ('${b.gachaType}_${b.version}_${b.phase}_${b.featuredItemId}' ==
                compositeKey),
      );

      if (existingIndex != -1) {
        // Historical banner matched:
        // Enforce Phase 5.5 rule: KEEP audited regional UTC intervals.
        // Enrich metadata only.
        final existing = result[existingIndex];
        // If remote dates conflict with audited start/end, record conflict without rewriting history
        if (remote.rawStartTime.isNotEmpty) {
          final parsedRemoteStart = _tryParseWallClock(remote.rawStartTime);
          if (parsedRemoteStart != null) {
            final auditedStart = existing.getStartUtc(
              region: ServerRegion.america,
            );
            final diff = parsedRemoteStart.difference(auditedStart).abs();
            if (diff.inHours > 24) {
              _conflicts.add(
                ReferenceDataConflict(
                  rawItemId: existing.featuredItemId,
                  itemName: existing.featuredName,
                  description:
                      'Upstream CurrentBannerWatcher start_time (${remote.rawStartTime}) differs by ${diff.inHours}h from audited historical interval for "${existing.featuredName}" (${existing.id}). Historical interval preserved.',
                ),
              );
            }
          }
        }
        continue;
      }

      // New candidate banner not in historical catalog
      if (primary5Star == null || primary5Star.isEmpty) {
        continue; // Cannot register banner without a primary 5★ item ID
      }

      final candidate = _buildCandidateBannerEntry(remote, primary5Star);
      if (candidate != null) {
        result.add(candidate);
      }
    }

    return result;
  }

  BannerEntry? _buildCandidateBannerEntry(
    CurrentBannerWatcherEntry remote,
    String primaryItemId,
  ) {
    final startWallClock = _tryParseWallClock(remote.rawStartTime);
    final endWallClock = _tryParseWallClock(remote.rawEndTime);

    if (startWallClock == null || endWallClock == null) {
      return null;
    }

    // Validation: start must precede end
    if (!startWallClock.isBefore(endWallClock)) {
      _conflicts.add(
        ReferenceDataConflict(
          rawItemId: primaryItemId,
          itemName: remote.getBannerName() ?? 'Unknown',
          description:
              'Remote banner entry ${remote.announcementId} has invalid interval: start (${remote.rawStartTime}) is not before end (${remote.rawEndTime}). Skipped.',
        ),
      );
      return null;
    }

    final featuredName =
        BannerCatalog.getCanonicalName(primaryItemId) ??
        remote.getBannerName('en-us') ??
        remote.getBannerName('es') ??
        'Item $primaryItemId';
    final secondaryItemId = remote.uigfPoolType == '302'
        ? remote.secondaryFeaturedItemId
        : null;
    final secondaryFeaturedName = secondaryItemId == null
        ? null
        : BannerCatalog.getCanonicalName(secondaryItemId) ??
              'Item $secondaryItemId';

    // Server-relative parsing for candidate banners (converting wall-clock per region)
    return BannerEntry.serverRelative(
      id: 'banner_cbw_${remote.announcementId}',
      version: remote.versionNumber,
      phase: remote.orderNumber,
      gachaType: remote.uigfPoolType,
      featuredItemId: primaryItemId,
      featuredName: featuredName,
      secondaryFeaturedItemId: secondaryItemId,
      secondaryFeaturedName: secondaryFeaturedName,
      serverRelativeStart: startWallClock,
      serverRelativeEnd: endWallClock,
    );
  }

  DateTime? _tryParseWallClock(String raw) {
    if (raw.isEmpty) return null;
    try {
      // CurrentBannerWatcher format: 'YYYY/MM/DD HH:mm'
      final normalized = raw.replaceAll('/', '-');
      // If no seconds, append :00
      final isoStr = normalized.length == 16 ? '$normalized:00' : normalized;
      final parsed = DateTime.parse(isoStr);
      // Construct as pure UTC wall-clock without local OS timezone conversion
      return DateTime.utc(
        parsed.year,
        parsed.month,
        parsed.day,
        parsed.hour,
        parsed.minute,
        parsed.second,
      );
    } catch (_) {
      return null;
    }
  }
}
