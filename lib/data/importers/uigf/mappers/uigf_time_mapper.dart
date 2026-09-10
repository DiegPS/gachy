/// Pure mathematical conversion between UIGF local-time strings ("YYYY-MM-DD HH:mm:ss")
/// and canonical UTC instants, strictly parameterized by the account's integer timezone offset.
///
/// Mathematical Invariant:
/// The host PC's civil timezone or daylight saving offset (e.g. CDMX UTC-6)
/// has zero influence on parsed or formatted timestamps.
class UigfTimeMapper {
  UigfTimeMapper._();

  /// Converts a UIGF local time string `"YYYY-MM-DD HH:mm:ss"` into a canonical UTC DateTime.
  ///
  /// Formula:
  ///   utcInstant = naiveLocalInstant - (timezoneOffsetHours * 3600 seconds)
  static DateTime parseToUtc(String timeString, int timezoneOffsetHours) {
    final clean = timeString.trim();
    final parts = clean.split(' ');
    if (parts.length != 2) {
      throw FormatException('Invalid UIGF time format "$timeString"');
    }

    final dateParts = parts[0].split('-').map(int.parse).toList();
    final timeParts = parts[1].split(':').map(int.parse).toList();

    final naiveLocal = DateTime.utc(
      dateParts[0],
      dateParts[1],
      dateParts[2],
      timeParts[0],
      timeParts[1],
      timeParts[2],
    );

    return naiveLocal.subtract(Duration(hours: timezoneOffsetHours));
  }

  /// Formats a canonical UTC DateTime into a UIGF local time string `"YYYY-MM-DD HH:mm:ss"`.
  ///
  /// Formula:
  ///   localInstant = utcInstant + (timezoneOffsetHours * 3600 seconds)
  static String formatFromUtc(DateTime utcInstant, int timezoneOffsetHours) {
    final utc = utcInstant.isUtc ? utcInstant : utcInstant.toUtc();
    final localTime = utc.add(Duration(hours: timezoneOffsetHours));

    final y = localTime.year.toString().padLeft(4, '0');
    final m = localTime.month.toString().padLeft(2, '0');
    final d = localTime.day.toString().padLeft(2, '0');
    final hh = localTime.hour.toString().padLeft(2, '0');
    final mm = localTime.minute.toString().padLeft(2, '0');
    final ss = localTime.second.toString().padLeft(2, '0');

    return '$y-$m-$d $hh:$mm:$ss';
  }
}
