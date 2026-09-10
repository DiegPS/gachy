import 'banner_catalog.dart';

/// Explicit time-aware timeline for Standard Pool membership transitions.
///
/// Implements Phase 5.5 Separation Invariant:
/// CurrentBannerWatcher describes promotional event banners only.
/// Standard Pool membership, historical 1-second boundary transitions,
/// and permanent pool entries (Tighnari, Dehya, Yumemizuki Mizuki, Keqing)
/// are governed strictly by this timeline and must NEVER be inferred or
/// altered by dynamic promotional banner feeds.
class StandardPoolTimeline {
  StandardPoolTimeline._();

  /// 1. Tighnari: Featured in 3.0 (2022-08-24 to 2022-09-09).
  ///    Entered Wanderlust Invocation (Standard Wish) in 3.1 on 2022-09-28 03:00:00 UTC.
  static final DateTime tighnariStandardDate = DateTime.utc(
    2022,
    9,
    28,
    3,
    0,
    0,
  );

  /// 2. Dehya: Featured in 3.5 (2023-03-01 to 2023-03-21).
  ///    Entered Wanderlust Invocation in 3.6 on 2023-04-12 03:00:00 UTC.
  static final DateTime dehyaStandardDate = DateTime.utc(2023, 4, 12, 3, 0, 0);

  /// 3. Yumemizuki Mizuki: Featured in 5.4 (2025-02-12 to 2025-03-04).
  ///    Enters Wanderlust Invocation in 5.5 on 2025-03-26 03:00:00 UTC.
  static final DateTime mizukiStandardDate = DateTime.utc(2025, 3, 26, 3, 0, 0);

  /// Keqing featured banner window in Version 1.3 ("Dance of Lanterns")
  static final DateTime keqingFeaturedStart = DateTime.utc(
    2021,
    2,
    17,
    18,
    0,
    0,
  );
  static final DateTime keqingFeaturedEnd = DateTime.utc(
    2021,
    3,
    2,
    15,
    59,
    59,
  );

  /// Capturing Radiance mechanic launch date (Version 5.0 launch)
  static final DateTime capturingRadianceLaunchDate = DateTime.utc(
    2024,
    8,
    28,
    3,
    0,
    0,
  );

  /// Evaluates whether a character belonged to the Standard Pool at the exact moment [date] of the wish.
  static bool isStandardAt(String nameOrId, DateTime date) {
    return BannerCatalog.isStandardAt(nameOrId, date);
  }

  /// Evaluates whether a character was promotional/event-exclusive at the exact moment [date] of the wish.
  static bool isPromotionalAt(String nameOrId, DateTime date) {
    return BannerCatalog.isPromotionalAt(nameOrId, date);
  }
}
