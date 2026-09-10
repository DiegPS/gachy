/// Dedicated DTO for a single Genshin Impact wish record in UIGF 4.2.
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Hk4eWish {
  final String uigfGachaType;
  final String gachaType;
  final String itemId;
  final String count;
  final String time;
  final String? name;
  final String? itemType;
  final String? rankType;
  final String id;
  final Map<String, dynamic> rawExtensions;

  const Uigf42Hk4eWish({
    required this.uigfGachaType,
    required this.gachaType,
    required this.itemId,
    this.count = '1',
    required this.time,
    this.name,
    this.itemType,
    this.rankType,
    required this.id,
    this.rawExtensions = const {},
  });

  factory Uigf42Hk4eWish.fromJson(Map<String, dynamic> json) {
    final extensions = <String, dynamic>{};
    json.forEach((key, value) {
      if (!const {
        'uigf_gacha_type',
        'gacha_type',
        'item_id',
        'count',
        'time',
        'name',
        'item_type',
        'rank_type',
        'id',
      }.contains(key)) {
        extensions[key] = value;
      }
    });

    return Uigf42Hk4eWish(
      uigfGachaType: json['uigf_gacha_type']?.toString() ?? '',
      gachaType: json['gacha_type']?.toString() ?? '',
      itemId: json['item_id']?.toString() ?? '',
      count: json['count']?.toString() ?? '1',
      time: json['time']?.toString() ?? '',
      name: json['name']?.toString(),
      itemType: json['item_type']?.toString(),
      rankType: json['rank_type']?.toString(),
      id: json['id']?.toString() ?? '',
      rawExtensions: extensions,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'uigf_gacha_type': uigfGachaType,
      'gacha_type': gachaType,
      'item_id': itemId,
      'count': count,
      'time': time,
      if (name != null) 'name': name,
      if (itemType != null) 'item_type': itemType,
      if (rankType != null) 'rank_type': rankType,
      'id': id,
    };
    rawExtensions.forEach((k, v) {
      if (!map.containsKey(k)) {
        map[k] = v;
      }
    });
    return map;
  }
}
