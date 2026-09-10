import 'dart:convert';

import '../../../../domain/models/account.dart';
import '../../../../domain/models/wish.dart';
import '../../../database/app_database.dart';
import '../models/uigf_42_document.dart';
import '../models/uigf_42_hk4e_account.dart';
import '../models/uigf_42_hk4e_wish.dart';
import '../models/uigf_42_hk4e_ugc_account.dart';
import '../models/uigf_42_hk4e_ugc_record.dart';
import '../models/uigf_42_info.dart';
import '../mappers/uigf_domain_mapper.dart';
import '../../../reference/server_time_helper.dart';

class UigfExportSummary {
  final int totalAccounts;
  final int totalWishes;
  final int totalUgcRecords;
  final int unresolvedItemIds;
  final String jsonString;

  const UigfExportSummary({
    required this.totalAccounts,
    required this.totalWishes,
    required this.totalUgcRecords,
    required this.unresolvedItemIds,
    required this.jsonString,
  });

  bool get hasUnresolvedIdentities => unresolvedItemIds > 0;
}

class Uigf42Exporter {
  const Uigf42Exporter();

  /// Exports wishes and optional UGC records for specified accounts into a UIGF 4.2 document.
  UigfExportSummary exportDocument({
    required List<
      ({Account account, List<Wish> wishes, List<UgcRecordEntry>? ugcRecords})
    >
    accountDatasets,
    String exportApp = 'Wishi',
    String exportAppVersion = '1.0.0',
    DateTime? now,
  }) {
    final effectiveNow = (now ?? DateTime.now()).toUtc();
    final exportTimestamp = effectiveNow.millisecondsSinceEpoch ~/ 1000;

    final info = Uigf42Info(
      exportTimestamp: exportTimestamp,
      exportApp: exportApp,
      exportAppVersion: exportAppVersion,
      version: 'v4.2',
    );

    int totalWishesCount = 0;
    int totalUgcCount = 0;
    int totalUnresolvedCount = 0;

    final hk4eAccounts = <Uigf42Hk4eAccount>[];
    final hk4eUgcAccounts = <Uigf42Hk4eUgcAccount>[];

    for (final dataset in accountDatasets) {
      final acc = dataset.account;
      final wishes = dataset.wishes;
      final ugcRecords = dataset.ugcRecords;

      final timezoneOffset = ServerTimeHelper.getUtcOffsetHours(
        server: acc.server,
        uid: acc.uid,
      );

      // Map wishes ascending by time, then by external ID
      final sortedWishes = List<Wish>.from(wishes)
        ..sort((a, b) {
          final cmp = a.time.compareTo(b.time);
          if (cmp != 0) return cmp;
          return (a.externalWishId ?? a.id).compareTo(b.externalWishId ?? b.id);
        });

      final uigfWishList = <Uigf42Hk4eWish>[];
      for (final w in sortedWishes) {
        final res = UigfDomainMapper.toUigfWish(
          w,
          timezoneOffsetHours: timezoneOffset,
        );
        uigfWishList.add(res.uigfWish);
        if (res.hasUnresolvedItemId) {
          totalUnresolvedCount++;
        }
      }

      if (uigfWishList.isNotEmpty) {
        totalWishesCount += uigfWishList.length;

        hk4eAccounts.add(
          Uigf42Hk4eAccount(
            uid: acc.uid,
            timezone: timezoneOffset,
            lang: 'es-es', // Default or account preference
            list: uigfWishList,
          ),
        );
      }

      // Map UGC records if present
      if (ugcRecords != null && ugcRecords.isNotEmpty) {
        final sortedUgc = List<UgcRecordEntry>.from(ugcRecords)
          ..sort((a, b) {
            final cmp = a.timeUtc.compareTo(b.timeUtc);
            if (cmp != 0) return cmp;
            return a.id.compareTo(b.id);
          });

        final ugcList = sortedUgc.map((rec) {
          return Uigf42Hk4eUgcRecord(
            id: rec.id,
            scheduleId: rec.scheduleId,
            itemType: rec.itemType,
            itemId: rec.itemId,
            itemName: rec.itemName,
            rankType: rec.rankType,
            time: rec.originalLocalTime,
            opGachaType: rec.opGachaType,
          );
        }).toList();

        totalUgcCount += ugcList.length;

        hk4eUgcAccounts.add(
          Uigf42Hk4eUgcAccount(
            uid: acc.uid,
            timezone: timezoneOffset,
            lang: 'es-es',
            list: ugcList,
          ),
        );
      }
    }

    final doc = Uigf42Document(
      info: info,
      hk4e: hk4eAccounts.isNotEmpty ? hk4eAccounts : null,
      hk4eUgc: hk4eUgcAccounts.isNotEmpty ? hk4eUgcAccounts : null,
    );

    const encoder = JsonEncoder.withIndent('  ');
    final jsonStr = encoder.convert(doc.toJson());

    return UigfExportSummary(
      totalAccounts: accountDatasets.length,
      totalWishes: totalWishesCount,
      totalUgcRecords: totalUgcCount,
      unresolvedItemIds: totalUnresolvedCount,
      jsonString: jsonStr,
    );
  }
}
