import 'uigf_42_info.dart';
import 'uigf_42_hk4e_account.dart';
import 'uigf_42_hk4e_ugc_account.dart';

/// Root document DTO for UIGF 4.2.
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Document {
  final Uigf42Info info;
  final List<Uigf42Hk4eAccount>? hk4e;
  final List<Uigf42Hk4eUgcAccount>? hk4eUgc;
  final Map<String, dynamic> rawExtensions;

  const Uigf42Document({
    required this.info,
    this.hk4e,
    this.hk4eUgc,
    this.rawExtensions = const {},
  });

  /// True if this document contains Genshin Impact wish history accounts.
  bool get hasGenshinData => hk4e != null && hk4e!.isNotEmpty;

  /// True if this document contains Genshin Impact Miliastra Wonderland / UGC records.
  bool get hasUgcData => hk4eUgc != null && hk4eUgc!.isNotEmpty;

  factory Uigf42Document.fromJson(Map<String, dynamic> json) {
    final rawInfo = json['info'];
    final info = rawInfo is Map<String, dynamic>
        ? Uigf42Info.fromJson(rawInfo)
        : rawInfo is Map
        ? Uigf42Info.fromJson(Map<String, dynamic>.from(rawInfo))
        : const Uigf42Info(
            exportTimestamp: 0,
            exportApp: '',
            exportAppVersion: '',
          );

    List<Uigf42Hk4eAccount>? hk4eAccounts;
    final rawHk4e = json['hk4e'];
    if (rawHk4e is List) {
      hk4eAccounts = [];
      for (final item in rawHk4e) {
        if (item is Map<String, dynamic>) {
          hk4eAccounts.add(Uigf42Hk4eAccount.fromJson(item));
        } else if (item is Map) {
          hk4eAccounts.add(
            Uigf42Hk4eAccount.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    List<Uigf42Hk4eUgcAccount>? hk4eUgcAccounts;
    final rawHk4eUgc = json['hk4e_ugc'];
    if (rawHk4eUgc is List) {
      hk4eUgcAccounts = [];
      for (final item in rawHk4eUgc) {
        if (item is Map<String, dynamic>) {
          hk4eUgcAccounts.add(Uigf42Hk4eUgcAccount.fromJson(item));
        } else if (item is Map) {
          hk4eUgcAccounts.add(
            Uigf42Hk4eUgcAccount.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final extensions = <String, dynamic>{};
    json.forEach((key, value) {
      if (key != 'info' && key != 'hk4e' && key != 'hk4e_ugc') {
        extensions[key] = value;
      }
    });

    return Uigf42Document(
      info: info,
      hk4e: hk4eAccounts,
      hk4eUgc: hk4eUgcAccounts,
      rawExtensions: extensions,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'info': info.toJson(),
      if (hk4e != null) 'hk4e': hk4e!.map((a) => a.toJson()).toList(),
      if (hk4eUgc != null) 'hk4e_ugc': hk4eUgc!.map((u) => u.toJson()).toList(),
    };
    rawExtensions.forEach((k, v) {
      if (!map.containsKey(k)) {
        map[k] = v;
      }
    });
    return map;
  }
}
