/// UIGF 4.2 document information metadata.
/// Uniformed Interchangeable GachaLog Format standard.
class Uigf42Info {
  static const String standardFormatName =
      'Uniformed Interchangeable GachaLog Format';
  static const String currentSpecVersion = 'v4.2';

  final int exportTimestamp;
  final String exportApp;
  final String exportAppVersion;
  final String version;
  final Map<String, dynamic> rawExtensions;

  const Uigf42Info({
    required this.exportTimestamp,
    required this.exportApp,
    required this.exportAppVersion,
    this.version = 'v4.2',
    this.rawExtensions = const {},
  });

  factory Uigf42Info.fromJson(Map<String, dynamic> json) {
    int timestamp = 0;
    final rawTs = json['export_timestamp'];
    if (rawTs is int) {
      timestamp = rawTs;
    } else if (rawTs is num) {
      timestamp = rawTs.toInt();
    } else if (rawTs is String) {
      timestamp = int.tryParse(rawTs) ?? 0;
    }

    final extensions = <String, dynamic>{};
    json.forEach((key, value) {
      if (key != 'export_timestamp' &&
          key != 'export_app' &&
          key != 'export_app_version' &&
          key != 'version') {
        extensions[key] = value;
      }
    });

    return Uigf42Info(
      exportTimestamp: timestamp,
      exportApp: json['export_app']?.toString() ?? '',
      exportAppVersion: json['export_app_version']?.toString() ?? '',
      version: json['version']?.toString() ?? 'v4.2',
      rawExtensions: extensions,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'export_timestamp': exportTimestamp,
      'export_app': exportApp,
      'export_app_version': exportAppVersion,
      'version': version,
    };
    rawExtensions.forEach((k, v) {
      if (!map.containsKey(k)) {
        map[k] = v;
      }
    });
    return map;
  }
}
