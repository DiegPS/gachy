/// Dedicated DTO for a Miliastra Wonderland / UGC record in UIGF 4.2 (`hk4e_ugc`).
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Hk4eUgcRecord {
  final String id;
  final String scheduleId;
  final String itemType;
  final String itemId;
  final String itemName;
  final String rankType;
  final String time;
  final String opGachaType;
  final Map<String, dynamic> rawExtensions;

  const Uigf42Hk4eUgcRecord({
    required this.id,
    required this.scheduleId,
    required this.itemType,
    required this.itemId,
    required this.itemName,
    required this.rankType,
    required this.time,
    required this.opGachaType,
    this.rawExtensions = const {},
  });

  factory Uigf42Hk4eUgcRecord.fromJson(Map<String, dynamic> json) {
    final extensions = <String, dynamic>{};
    json.forEach((key, value) {
      if (!const {
        'id',
        'schedule_id',
        'item_type',
        'item_id',
        'item_name',
        'rank_type',
        'time',
        'op_gacha_type',
      }.contains(key)) {
        extensions[key] = value;
      }
    });

    return Uigf42Hk4eUgcRecord(
      id: json['id']?.toString() ?? '',
      scheduleId: json['schedule_id']?.toString() ?? '',
      itemType: json['item_type']?.toString() ?? '',
      itemId: json['item_id']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      rankType: json['rank_type']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      opGachaType: json['op_gacha_type']?.toString() ?? '',
      rawExtensions: extensions,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'schedule_id': scheduleId,
      'item_type': itemType,
      'item_id': itemId,
      'item_name': itemName,
      'rank_type': rankType,
      'time': time,
      'op_gacha_type': opGachaType,
    };
    rawExtensions.forEach((k, v) {
      if (!map.containsKey(k)) {
        map[k] = v;
      }
    });
    return map;
  }
}
