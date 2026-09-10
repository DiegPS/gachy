/// Exact Banner Registry Entry representing an active banner interval
/// with server/region semantics, slot distinction (301 vs 400),
/// version, phase, and featured character Item ID.
library;

import 'server_time_helper.dart';

export 'server_time_helper.dart';

class BannerEntry {
  final String id;
  final String version;
  final int phase; // 1 or 2
  final String gachaType; // '301' (Character Event), '400' (Character Event-2), '302' (Weapon)
  final String featuredItemId;
  final String featuredName;
  final String? secondaryFeaturedItemId;
  final String? secondaryFeaturedName;

  /// Explicit UTC start instant per server region
  final Map<ServerRegion, DateTime> regionalStartUtc;

  /// Explicit UTC end instant per server region
  final Map<ServerRegion, DateTime> regionalEndUtc;

  const BannerEntry({
    required this.id,
    required this.version,
    required this.phase,
    required this.gachaType,
    required this.featuredItemId,
    required this.featuredName,
    this.secondaryFeaturedItemId,
    this.secondaryFeaturedName,
    required this.regionalStartUtc,
    required this.regionalEndUtc,
  });

  /// Factory for universal launch banners (universal maintenance completion).
  factory BannerEntry.universal({
    required String id,
    required String version,
    required int phase,
    required String gachaType,
    required String featuredItemId,
    required String featuredName,
    String? secondaryFeaturedItemId,
    String? secondaryFeaturedName,
    required DateTime universalStartUtc,
    required DateTime universalEndUtc,
  }) {
    return BannerEntry(
      id: id,
      version: version,
      phase: phase,
      gachaType: gachaType,
      featuredItemId: featuredItemId,
      featuredName: featuredName,
      secondaryFeaturedItemId: secondaryFeaturedItemId,
      secondaryFeaturedName: secondaryFeaturedName,
      regionalStartUtc: {
        for (final r in ServerRegion.values) r: universalStartUtc,
      },
      regionalEndUtc: {for (final r in ServerRegion.values) r: universalEndUtc},
    );
  }

  /// Factory for server-relative banners (Phase 2 wall-clock times converted strictly to UTC per region).
  factory BannerEntry.serverRelative({
    required String id,
    required String version,
    required int phase,
    required String gachaType,
    required String featuredItemId,
    required String featuredName,
    String? secondaryFeaturedItemId,
    String? secondaryFeaturedName,
    required DateTime serverRelativeStart,
    required DateTime serverRelativeEnd,
  }) {
    return BannerEntry(
      id: id,
      version: version,
      phase: phase,
      gachaType: gachaType,
      featuredItemId: featuredItemId,
      featuredName: featuredName,
      secondaryFeaturedItemId: secondaryFeaturedItemId,
      secondaryFeaturedName: secondaryFeaturedName,
      regionalStartUtc: {
        for (final r in ServerRegion.values)
          r: ServerTimeHelper.serverTimeToUtc(serverRelativeStart, region: r),
      },
      regionalEndUtc: {
        for (final r in ServerRegion.values)
          r: ServerTimeHelper.serverTimeToUtc(serverRelativeEnd, region: r),
      },
    );
  }

  /// Factory for mixed banners (universal UTC maintenance start, server-relative wall clock end).
  factory BannerEntry.universalStartServerEnd({
    required String id,
    required String version,
    required int phase,
    required String gachaType,
    required String featuredItemId,
    required String featuredName,
    String? secondaryFeaturedItemId,
    String? secondaryFeaturedName,
    required DateTime universalStartUtc,
    required DateTime serverRelativeEnd,
  }) {
    return BannerEntry(
      id: id,
      version: version,
      phase: phase,
      gachaType: gachaType,
      featuredItemId: featuredItemId,
      featuredName: featuredName,
      secondaryFeaturedItemId: secondaryFeaturedItemId,
      secondaryFeaturedName: secondaryFeaturedName,
      regionalStartUtc: {
        for (final r in ServerRegion.values) r: universalStartUtc,
      },
      regionalEndUtc: {
        for (final r in ServerRegion.values)
          r: ServerTimeHelper.serverTimeToUtc(serverRelativeEnd, region: r),
      },
    );
  }

  /// Evaluates exact UTC start instant for this banner given the user's server/region.
  DateTime getStartUtc({ServerRegion? region, String? server, String? uid}) {
    final effectiveRegion =
        region ?? ServerRegion.resolve(accountServer: server, uid: uid);
    return regionalStartUtc[effectiveRegion] ??
        regionalStartUtc[ServerRegion.america] ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }

  /// Evaluates exact UTC end instant for this banner given the user's server/region.
  DateTime getEndUtc({ServerRegion? region, String? server, String? uid}) {
    final effectiveRegion =
        region ?? ServerRegion.resolve(accountServer: server, uid: uid);
    return regionalEndUtc[effectiveRegion] ??
        regionalEndUtc[ServerRegion.america] ??
        DateTime.utc(2100);
  }

  /// Checks if this banner entry is active at the exact instant of the pull.
  bool isActiveAt({
    required DateTime wishTimeUtc,
    required String gachaType,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    // Distinct slot matching: 301 vs 400
    if (this.gachaType != gachaType) return false;

    final start = getStartUtc(region: region, server: server, uid: uid);
    final end = getEndUtc(region: region, server: server, uid: uid);

    // Closed interval [start, end] in UTC
    return !wishTimeUtc.isBefore(start) && !wishTimeUtc.isAfter(end);
  }

  /// Checks if this banner interval is active at the given instant regardless of slot.
  bool isIntervalActiveAt({
    required DateTime wishTimeUtc,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    final start = getStartUtc(region: region, server: server, uid: uid);
    final end = getEndUtc(region: region, server: server, uid: uid);
    return !wishTimeUtc.isBefore(start) && !wishTimeUtc.isAfter(end);
  }
}
