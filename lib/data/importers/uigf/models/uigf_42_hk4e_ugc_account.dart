import 'uigf_42_hk4e_ugc_record.dart';

/// Dedicated DTO for a Miliastra Wonderland account in UIGF 4.2 (`hk4e_ugc`).
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Hk4eUgcAccount {
  final String uid;
  final int timezone;
  final String? lang;
  final List<Uigf42Hk4eUgcRecord> list;
  final Map<String, dynamic> rawExtensions;

  const Uigf42Hk4eUgcAccount({
    required this.uid,
    required this.timezone,
    this.lang,
    required this.list,
    this.rawExtensions = const {},
  });

  factory Uigf42Hk4eUgcAccount.fromJson(Map<String, dynamic> json) {
    String uid = '';
    final rawUid = json['uid'];
    if (rawUid != null) {
      uid = rawUid.toString().trim();
    }

    int timezone = 0;
    final rawTz = json['timezone'];
    if (rawTz is int) {
      timezone = rawTz;
    } else if (rawTz is num) {
      timezone = rawTz.toInt();
    } else if (rawTz is String) {
      timezone = int.tryParse(rawTz) ?? 0;
    }

    final rawList = json['list'];
    final records = <Uigf42Hk4eUgcRecord>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          records.add(Uigf42Hk4eUgcRecord.fromJson(item));
        } else if (item is Map) {
          records.add(
            Uigf42Hk4eUgcRecord.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final extensions = <String, dynamic>{};
    json.forEach((key, value) {
      if (!const {'uid', 'timezone', 'lang', 'list'}.contains(key)) {
        extensions[key] = value;
      }
    });

    return Uigf42Hk4eUgcAccount(
      uid: uid,
      timezone: timezone,
      lang: json['lang']?.toString(),
      list: records,
      rawExtensions: extensions,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'uid': uid,
      'timezone': timezone,
      if (lang != null) 'lang': lang,
      'list': list.map((r) => r.toJson()).toList(),
    };
    rawExtensions.forEach((k, v) {
      if (!map.containsKey(k)) {
        map[k] = v;
      }
    });
    return map;
  }
}
