/// UIGF 4.2 account used by the `hkrpg` and `nap` sections.
class Uigf42GameAccount {
  const Uigf42GameAccount({
    required this.uid,
    required this.timezone,
    this.lang,
    required this.list,
  });

  final String uid;
  final int timezone;
  final String? lang;
  final List<Uigf42GamePull> list;

  factory Uigf42GameAccount.fromJson(Map<String, dynamic> json) {
    final rawList = json['list'];
    return Uigf42GameAccount(
      uid: json['uid']?.toString().trim() ?? '',
      timezone: json['timezone'] is num
          ? (json['timezone'] as num).toInt()
          : int.tryParse(json['timezone']?.toString() ?? '') ?? 0,
      lang: json['lang']?.toString(),
      list: rawList is List
          ? rawList
                .whereType<Map>()
                .map(
                  (item) =>
                      Uigf42GamePull.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList(growable: false)
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'timezone': timezone,
    if (lang != null) 'lang': lang,
    'list': list.map((item) => item.toJson()).toList(growable: false),
  };
}

class Uigf42GamePull {
  const Uigf42GamePull({
    this.gachaId,
    required this.gachaType,
    required this.itemId,
    this.count = '1',
    required this.time,
    this.name,
    this.itemType,
    this.rankType,
    required this.id,
  });

  final String? gachaId;
  final String gachaType;
  final String itemId;
  final String count;
  final String time;
  final String? name;
  final String? itemType;
  final String? rankType;
  final String id;

  factory Uigf42GamePull.fromJson(Map<String, dynamic> json) => Uigf42GamePull(
    gachaId: json['gacha_id']?.toString(),
    gachaType: json['gacha_type']?.toString() ?? '',
    itemId: json['item_id']?.toString() ?? '',
    count: json['count']?.toString() ?? '1',
    time: json['time']?.toString() ?? '',
    name: json['name']?.toString(),
    itemType: json['item_type']?.toString(),
    rankType: json['rank_type']?.toString(),
    id: json['id']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (gachaId != null && gachaId!.isNotEmpty) 'gacha_id': gachaId,
    'gacha_type': gachaType,
    'item_id': itemId,
    'count': count,
    'time': time,
    if (name != null) 'name': name,
    if (itemType != null) 'item_type': itemType,
    if (rankType != null) 'rank_type': rankType,
    'id': id,
  };
}
