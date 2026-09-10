import '../dictionary/uigf_dictionary.dart';

/// Single promotional banner entry parsed from UIGF-org CurrentBannerWatcher feed.
///
/// Implements Phase 5.5 Invariants:
/// 1. UpOrangeList and UpPurpleList arrive as JSON numbers (or digit strings) and are normalized to canonical String IDs.
/// 2. UIGF_pool_type supports 301, 400, 302, 500.
/// 3. start_time and end_time are preserved as raw unanchored wall-clock strings without OS timezone interference.
class CurrentBannerWatcherEntry {
  final String announcementId;
  final List<String> upOrangeList; // 5★ featured item IDs
  final List<String> upPurpleList; // 4★ featured item IDs
  final String uigfPoolType; // '301', '400', '302', '500'
  final String rawStartTime;
  final String rawEndTime;
  final String timeSource;
  final String timeConfidence;
  final String versionNumber;
  final int orderNumber;
  final Map<String, String> localizedNames;
  final Map<String, String> localizedImages;
  final Map<String, dynamic> extraFields;

  const CurrentBannerWatcherEntry({
    required this.announcementId,
    required this.upOrangeList,
    required this.upPurpleList,
    required this.uigfPoolType,
    required this.rawStartTime,
    required this.rawEndTime,
    this.timeSource = 'uigfCurrentBannerWatcher',
    this.timeConfidence = 'unanchoredWallClock',
    required this.versionNumber,
    required this.orderNumber,
    required this.localizedNames,
    required this.localizedImages,
    this.extraFields = const {},
  });

  /// Stable source identifier
  String get sourceKey => 'uigf-cbw:$announcementId';

  /// Primary featured 5★ Item ID (first in UpOrangeList if present)
  String? get primaryFeaturedItemId =>
      upOrangeList.isNotEmpty ? upOrangeList.first : null;

  /// Secondary featured 5★ Item ID for dual-rate-up weapon banners.
  String? get secondaryFeaturedItemId =>
      upOrangeList.length > 1 ? upOrangeList[1] : null;

  /// Returns localized banner name for [lang] with fallback to 'en-us' or first available.
  String? getBannerName([String lang = 'es']) {
    return localizedNames[lang] ??
        localizedNames['es'] ??
        localizedNames['en-us'] ??
        localizedNames['en'] ??
        localizedNames.values.firstOrNull;
  }

  /// Returns localized banner image URL for [lang] with fallback.
  String? getBannerImage([String lang = 'es']) {
    return localizedImages[lang] ??
        localizedImages['es'] ??
        localizedImages['en-us'] ??
        localizedImages['en'] ??
        localizedImages.values.firstOrNull;
  }

  factory CurrentBannerWatcherEntry.fromJson(
    String announcementId,
    Map<String, dynamic> json,
  ) {
    // 1. Normalize 5★ UpOrangeList
    final rawOrange = json['UpOrangeList'];
    final orangeList = <String>[];
    if (rawOrange is List) {
      for (final item in rawOrange) {
        try {
          orangeList.add(normalizeItemId(item));
        } catch (_) {}
      }
    }

    // 2. Normalize 4★ UpPurpleList
    final rawPurple = json['UpPurpleList'];
    final purpleList = <String>[];
    if (rawPurple is List) {
      for (final item in rawPurple) {
        try {
          purpleList.add(normalizeItemId(item));
        } catch (_) {}
      }
    }

    // 3. Pool type: 301, 400, 302, 500
    final rawPool = json['UIGF_pool_type'];
    final poolTypeStr = rawPool?.toString().trim() ?? '301';

    // 4. Raw wall-clock times (DO NOT parse as UTC/local!)
    final startTimeStr = json['start_time']?.toString().trim() ?? '';
    final endTimeStr = json['end_time']?.toString().trim() ?? '';

    // 5. Version and order
    final versionStr = json['version_number']?.toString().trim() ?? '';
    final orderNum = json['order_number'] is int
        ? json['order_number'] as int
        : int.tryParse(json['order_number']?.toString() ?? '1') ?? 1;

    // 6. Localized names & images
    final names = <String, String>{};
    final images = <String, String>{};
    final extras = <String, dynamic>{};

    const knownNonLocaleKeys = {
      'UpOrangeList',
      'UpPurpleList',
      'UIGF_pool_type',
      'start_time',
      'end_time',
      'version_number',
      'order_number',
    };

    for (final entry in json.entries) {
      if (knownNonLocaleKeys.contains(entry.key)) continue;

      if (entry.value is Map) {
        final locMap = Map<String, dynamic>.from(entry.value as Map);
        final bName = locMap['banner_name']?.toString();
        final bImg = locMap['banner_image']?.toString();
        if (bName != null && bName.isNotEmpty) {
          names[entry.key] = bName;
        }
        if (bImg != null && bImg.isNotEmpty) {
          images[entry.key] = bImg;
        }
      } else {
        extras[entry.key] = entry.value;
      }
    }

    return CurrentBannerWatcherEntry(
      announcementId: announcementId,
      upOrangeList: orangeList,
      upPurpleList: purpleList,
      uigfPoolType: poolTypeStr,
      rawStartTime: startTimeStr,
      rawEndTime: endTimeStr,
      versionNumber: versionStr,
      orderNumber: orderNum,
      localizedNames: names,
      localizedImages: images,
      extraFields: extras,
    );
  }
}
