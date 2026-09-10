import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../data/reference/server_time_helper.dart';

/// Central presentation policy for persisted UTC instants.
///
/// Wish activity is shown in the fixed Genshin server timezone. Application
/// operations (backups, cache refreshes) are shown in the host's civil time.
class AppDateTimeFormatter {
  final String locale;

  AppDateTimeFormatter(Locale locale) : locale = locale.toLanguageTag();

  factory AppDateTimeFormatter.of(BuildContext context) =>
      AppDateTimeFormatter(Localizations.localeOf(context));

  String serverDate(DateTime utc, {String? server, String? uid}) =>
      DateFormat.yMMMd(
        locale,
      ).format(ServerTimeHelper.utcToServerTime(utc, server: server, uid: uid));

  String serverDateTime(DateTime utc, {String? server, String? uid}) {
    final value = ServerTimeHelper.utcToServerTime(
      utc,
      server: server,
      uid: uid,
    );
    return '${DateFormat.yMMMd(locale).format(value)} · ${DateFormat.Hm(locale).format(value)}';
  }

  String localDateTime(DateTime utc) {
    final value = utc.toLocal();
    return '${DateFormat.yMMMd(locale).format(value)} · ${DateFormat.Hm(locale).format(value)}';
  }

  String localLongDate(DateTime utc) =>
      DateFormat.yMMMMd(locale).format(utc.toLocal());

  String calendarDate(DateTime wallClockDate) =>
      DateFormat.yMMMMd(locale).format(wallClockDate);
}
