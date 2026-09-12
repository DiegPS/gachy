/// Explicit server region, time conversion, and wish instant models.
/// Guarantees that Genshin Impact server timestamps are never converted
/// or evaluated using the host PC's operating system local timezone.
library;

import '../../domain/games/game_id.dart';

enum ServerRegion {
  america(offsetHours: -5, apiCode: 'os_usa', displayName: 'America'),
  europe(offsetHours: 1, apiCode: 'os_euro', displayName: 'Europe'),
  asia(offsetHours: 8, apiCode: 'os_asia', displayName: 'Asia'),
  twHkMo(offsetHours: 8, apiCode: 'os_cht', displayName: 'TW/HK/MO'),
  chinaOfficial(
    offsetHours: 8,
    apiCode: 'cn_gf01',
    displayName: 'China (Official)',
  ),
  chinaChannel(
    offsetHours: 8,
    apiCode: 'cn_qd01',
    displayName: 'China (Channel)',
  );

  final int offsetHours;
  final String apiCode;
  final String displayName;

  const ServerRegion({
    required this.offsetHours,
    required this.apiCode,
    required this.displayName,
  });

  /// Formalized description strictly indicating fixed UTC offset, preventing
  /// any confusion with host operating system civil timezones or daylight saving time.
  String get fixedUtcLabel {
    return fixedUtcLabelFor('Genshin');
  }

  String fixedUtcLabelFor(String gameName) {
    final sign = offsetHours >= 0 ? '+' : '';
    return '$gameName $displayName server time (fixed UTC$sign$offsetHours)';
  }

  /// Resolves the authentic server region according to strict source priority:
  /// 1. Explicit [accountServer] persisted from account/import.
  /// 2. HoYoverse [regionCode] from Wish History URL context.
  /// 3. [uid] prefix ONLY as a fallback (`1...`/`2...` -> Mainland
  ///    official, `5...` -> Mainland channel, `6...` -> America,
  ///    `7...` -> Europe, `8...`/`18...` -> Asia, `9...` -> TW/HK/MO).
  static ServerRegion resolve({
    String? accountServer,
    String? regionCode,
    String? uid,
    GameId gameId = GameId.genshinImpact,
  }) {
    // 1. Explicit account server
    final s = accountServer?.toLowerCase().trim() ?? '';
    if (s.isNotEmpty) {
      if (s.contains('america') || s.contains('usa') || s == 'os_usa') {
        return ServerRegion.america;
      }
      if (s.contains('euro') || s == 'os_euro') {
        return ServerRegion.europe;
      }
      if (s.contains('asia') || s == 'os_asia') {
        return ServerRegion.asia;
      }
      if (s.contains('cht') ||
          s.contains('tw') ||
          s.contains('hk') ||
          s.contains('mo') ||
          s == 'os_cht') {
        return ServerRegion.twHkMo;
      }
      if (s.contains('cn_qd01') ||
          s.contains('china (channel)') ||
          s.contains('world tree') ||
          s.contains('世界树')) {
        return ServerRegion.chinaChannel;
      }
      if (s.contains('cn_gf01') ||
          s.contains('china') ||
          s.contains('celestia') ||
          s.contains('天空岛')) {
        return ServerRegion.chinaOfficial;
      }
    }

    // 2. HoYoverse region code from gacha query params
    final r = regionCode?.toLowerCase().trim() ?? '';
    if (r.isNotEmpty) {
      if (r == 'os_usa' || r == 'prod_official_usa' || r == 'prod_gf_us') {
        return ServerRegion.america;
      }
      if (r == 'os_euro' ||
          r == 'prod_official_eur' ||
          r == 'prod_official_euro' ||
          r == 'prod_gf_eu') {
        return ServerRegion.europe;
      }
      if (r == 'os_asia' || r == 'prod_official_asia' || r == 'prod_gf_jp') {
        return ServerRegion.asia;
      }
      if (r == 'os_cht' || r == 'prod_official_cht' || r == 'prod_gf_sg') {
        return ServerRegion.twHkMo;
      }
      if (r == 'cn_gf01' || r == 'prod_gf_cn') {
        return ServerRegion.chinaOfficial;
      }
      if (r == 'cn_qd01' || r == 'prod_qd_cn') {
        return ServerRegion.chinaChannel;
      }
    }

    // 3. Fallback to UID prefix
    final u = uid?.trim() ?? '';
    if (gameId == GameId.zenlessZoneZero) {
      if (u.startsWith('10')) return ServerRegion.america;
      if (u.startsWith('15')) return ServerRegion.europe;
      if (u.startsWith('13')) return ServerRegion.asia;
      if (u.startsWith('17')) return ServerRegion.twHkMo;
    }
    // Modern Asia UIDs may be ten digits and start with 18, so this must be
    // checked before the Mainland China `1...` prefix.
    if (u.startsWith('18')) return ServerRegion.asia;
    if (u.startsWith('1') || u.startsWith('2')) {
      return ServerRegion.chinaOfficial;
    }
    if (u.startsWith('5')) return ServerRegion.chinaChannel;
    if (u.startsWith('6')) return ServerRegion.america;
    if (u.startsWith('7')) return ServerRegion.europe;
    if (u.startsWith('8')) return ServerRegion.asia;
    if (u.startsWith('9')) return ServerRegion.twHkMo;

    // Default to America for this client installation if completely unspecified
    return ServerRegion.america;
  }
}

class ServerTimeHelper {
  /// Legacy and convenience helper returning the integer offset hours.
  static int getUtcOffsetHours({
    String? server,
    String? uid,
    String? regionCode,
    GameId gameId = GameId.genshinImpact,
  }) {
    return ServerRegion.resolve(
      accountServer: server,
      uid: uid,
      regionCode: regionCode,
      gameId: gameId,
    ).offsetHours;
  }

  /// Converts an exact UTC instant to server-local wall clock time.
  static DateTime utcToServerTime(
    DateTime utcTime, {
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    final effectiveRegion =
        region ?? ServerRegion.resolve(accountServer: server, uid: uid);
    final utc = utcTime.isUtc ? utcTime : utcTime.toUtc();
    return utc.add(Duration(hours: effectiveRegion.offsetHours));
  }

  /// Converts a server-local wall clock time to an exact UTC instant.
  static DateTime serverTimeToUtc(
    DateTime serverTime, {
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    final effectiveRegion =
        region ?? ServerRegion.resolve(accountServer: server, uid: uid);
    // Treat the incoming DateTime as a naive server-local instant
    return DateTime.utc(
      serverTime.year,
      serverTime.month,
      serverTime.day,
      serverTime.hour,
      serverTime.minute,
      serverTime.second,
      serverTime.millisecond,
      serverTime.microsecond,
    ).subtract(Duration(hours: effectiveRegion.offsetHours));
  }

  /// Parses an API timestamp string `"YYYY-MM-DD HH:mm:ss"` received from HoYoverse
  /// using the explicit [region] without ever involving the host OS timezone.
  static DateTime parseApiServerTimeToUtc(
    String rawTimeString, {
    ServerRegion region = ServerRegion.america,
  }) {
    final clean = rawTimeString.trim();
    final parts = clean.split(' ');
    if (parts.length == 2) {
      final dateParts = parts[0].split('-').map(int.parse).toList();
      final timeParts = parts[1].split(':').map(int.parse).toList();

      final naiveServer = DateTime.utc(
        dateParts[0],
        dateParts[1],
        dateParts[2],
        timeParts[0],
        timeParts[1],
        timeParts[2],
      );
      return naiveServer.subtract(Duration(hours: region.offsetHours));
    }
    // Fallback: append Z if none to force UTC interpretation
    return DateTime.parse(clean.endsWith('Z') ? clean : '${clean}Z')
        .subtract(Duration(hours: region.offsetHours));
  }
}

/// Strongly-typed wish instant separating stored UTC, server-local, and host OS time.
class WishInstant {
  final DateTime utc;

  const WishInstant.fromUtc(this.utc);

  factory WishInstant.fromUnixSeconds(int seconds) {
    return WishInstant.fromUtc(
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true),
    );
  }

  /// Evaluates server-local wall clock time for a given [region].
  DateTime serverTime([ServerRegion region = ServerRegion.america]) {
    return ServerTimeHelper.utcToServerTime(utc, region: region);
  }

  /// Diagnostic-only host PC local time (never used for domain resolution).
  DateTime hostMachineLocalTime() {
    return utc.toLocal();
  }

  @override
  String toString() => utc.toIso8601String();
}
