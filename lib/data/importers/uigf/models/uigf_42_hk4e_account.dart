import 'uigf_42_hk4e_wish.dart';

/// Dedicated DTO for a single Genshin Impact account in UIGF 4.2.
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Hk4eAccount {
  final String uid;
  final int timezone;
  final String? lang;
  final List<Uigf42Hk4eWish> list;
  final Map<String, dynamic> rawExtensions;

  const Uigf42Hk4eAccount({
    required this.uid,
    required this.timezone,
    this.lang,
    required this.list,
    this.rawExtensions = const {},
  });

  factory Uigf42Hk4eAccount.fromJson(Map<String, dynamic> json) {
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
    final wishes = <Uigf42Hk4eWish>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          wishes.add(Uigf42Hk4eWish.fromJson(item));
        } else if (item is Map) {
          wishes.add(Uigf42Hk4eWish.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final extensions = <String, dynamic>{};
    json.forEach((key, value) {
      if (!const {'uid', 'timezone', 'lang', 'list'}.contains(key)) {
        extensions[key] = value;
      }
    });

    return Uigf42Hk4eAccount(
      uid: uid,
      timezone: timezone,
      lang: json['lang']?.toString(),
      list: wishes,
      rawExtensions: extensions,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'uid': uid,
      'timezone': timezone,
      if (lang != null) 'lang': lang,
      'list': list.map((w) => w.toJson()).toList(),
    };
    rawExtensions.forEach((k, v) {
      if (!map.containsKey(k)) {
        map[k] = v;
      }
    });
    return map;
  }
}
