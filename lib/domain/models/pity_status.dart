import 'banner_type.dart';

enum GuaranteeState {
  guaranteed,
  notGuaranteed,
  unknown;

  String get label {
    switch (this) {
      case GuaranteeState.guaranteed:
        return 'Guaranteed';
      case GuaranteeState.notGuaranteed:
        return '50/50';
      case GuaranteeState.unknown:
        return 'Unknown';
    }
  }

  String get tooltipText {
    switch (this) {
      case GuaranteeState.guaranteed:
        return 'The next 5★ character will be the featured character.';
      case GuaranteeState.notGuaranteed:
        return 'The next 5★ has standard 50/50 win chance.';
      case GuaranteeState.unknown:
        return 'Your imported history does not contain enough previous wishes to determine this state.';
    }
  }
}

enum RadianceState {
  normal,
  inactive,
  unknown,
  @Deprecated('Use normal instead')
  known,
  @Deprecated('Use normal instead')
  estimated;

  String get label {
    switch (this) {
      case RadianceState.normal:
        return 'Normal';
      case RadianceState.inactive:
        return 'Inactive';
      case RadianceState.unknown:
        return 'Unknown';
      case RadianceState.known:
      case RadianceState.estimated:
        return 'Normal';
    }
  }
}

class BannerPityInfo {
  final BannerType bannerType;
  final int currentPity;
  final int fourStarPity;
  final GuaranteeState guaranteeState;
  final RadianceState radianceState;
  final int radianceCount;
  final int radianceMax;
  final int? fatePoints;
  final int maxFatePoints;
  final bool isHistoryComplete;

  const BannerPityInfo({
    required this.bannerType,
    required this.currentPity,
    required this.fourStarPity,
    required this.guaranteeState,
    this.radianceState = RadianceState.unknown,
    this.radianceCount = 0,
    this.radianceMax = 3,
    this.fatePoints,
    this.maxFatePoints = 1,
    this.isHistoryComplete = true,
  });

  bool get isFatePointConfigured => fatePoints != null;

  int get pullsToHardPity => (bannerType.hardPity - currentPity > 0)
      ? bannerType.hardPity - currentPity
      : 0;

  int get pullsToSoftPity => (bannerType.softPity - currentPity > 0)
      ? bannerType.softPity - currentPity
      : 0;

  double get progressToHardPity =>
      (currentPity / bannerType.hardPity).clamp(0.0, 1.0);
  double get progressToFourStar => (fourStarPity / 10).clamp(0.0, 1.0);

  BannerPityInfo copyWith({
    BannerType? bannerType,
    int? currentPity,
    int? fourStarPity,
    GuaranteeState? guaranteeState,
    RadianceState? radianceState,
    int? radianceCount,
    int? radianceMax,
    int? fatePoints,
    int? maxFatePoints,
    bool? isHistoryComplete,
  }) {
    return BannerPityInfo(
      bannerType: bannerType ?? this.bannerType,
      currentPity: currentPity ?? this.currentPity,
      fourStarPity: fourStarPity ?? this.fourStarPity,
      guaranteeState: guaranteeState ?? this.guaranteeState,
      radianceState: radianceState ?? this.radianceState,
      radianceCount: radianceCount ?? this.radianceCount,
      radianceMax: radianceMax ?? this.radianceMax,
      fatePoints: fatePoints ?? this.fatePoints,
      maxFatePoints: maxFatePoints ?? this.maxFatePoints,
      isHistoryComplete: isHistoryComplete ?? this.isHistoryComplete,
    );
  }
}
