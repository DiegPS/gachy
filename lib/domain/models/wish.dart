import '../games/game_id.dart';
import '../games/pull_record.dart';
import 'banner_type.dart';
import 'resolved_wish_identity.dart';
import 'wish_outcome.dart';

export 'resolved_wish_identity.dart';
export 'wish_outcome.dart';

enum WishItemType {
  character,
  weapon,
  companion;

  String get displayName => switch (this) {
    WishItemType.character => 'Character',
    WishItemType.weapon => 'Weapon',
    WishItemType.companion => 'Bangboo',
  };
}

enum WishResult {
  featured,
  offBanner,
  guaranteed,
  unknown,
  notApplicable;

  String get displayName {
    switch (this) {
      case WishResult.featured:
        return 'Featured';
      case WishResult.offBanner:
        return 'Off-banner (Lost 50/50)';
      case WishResult.guaranteed:
        return 'Guaranteed';
      case WishResult.unknown:
        return 'Unknown';
      case WishResult.notApplicable:
        return 'Standard';
    }
  }
}

enum WishSource {
  automatic,
  uigf,
  paimonBackup,
  manual,
  appBackup;

  String get displayName {
    switch (this) {
      case WishSource.automatic:
        return 'Genshin Auto';
      case WishSource.uigf:
        return 'UIGF Import';
      case WishSource.paimonBackup:
        return 'Paimon.moe';
      case WishSource.manual:
        return 'Manual Entry';
      case WishSource.appBackup:
        return 'Backup Restore';
    }
  }
}

class Wish implements PullRecord {
  @override
  final GameId gameId;

  @override
  String get recordId => id;

  @override
  String? get externalRecordId => externalWishId;

  @override
  DateTime get occurredAt => time;

  @override
  String get poolCode => gachaType;

  final String id;
  @override
  final String accountId;
  final String? externalWishId;
  final DateTime time;
  @override
  final String itemName;
  @override
  final String? itemId;
  String? get rawItemId => itemId;
  final ResolvedWishIdentity? resolvedIdentity;
  final WishItemType itemType;
  @override
  final int rarity; // 3, 4, 5
  final String gachaType;
  final BannerType bannerType;
  final String? bannerId;
  final String? bannerName;
  final WishSource source;
  final String? importSessionId;
  final int pity; // 5★ pull pity counter
  final int? fourStarPity; // 4★ pull pity counter

  // Separate outcome dimensions per Phase 3.2.1
  final FeaturedStatus featuredStatus;
  final AcquisitionContext acquisitionContext;
  final RadianceResolution radianceResolution;

  /// Derived from the visible pity chain. True when the pull follows at least
  /// two loss/guarantee cycles and deserves an explicit user confirmation.
  final bool radianceReviewSuggested;
  final int? resolvedWithCatalogVersion;

  final String? previousFiveStarName;
  final int? wishesSincePreviousFiveStar;
  final String? rawLang;
  final DateTime createdAt;

  final WishResult? _legacyResult;

  const Wish({
    this.gameId = GameId.genshinImpact,
    required this.id,
    required this.accountId,
    this.externalWishId,
    required this.time,
    required this.itemName,
    this.itemId,
    this.resolvedIdentity,
    required this.itemType,
    required this.rarity,
    required this.gachaType,
    required this.bannerType,
    this.bannerId,
    this.bannerName,
    required this.source,
    this.importSessionId,
    required this.pity,
    this.fourStarPity,
    this.rawLang,
    WishResult? result,
    FeaturedStatus? featuredStatus,
    AcquisitionContext? acquisitionContext,
    RadianceResolution? radianceResolution,
    this.radianceReviewSuggested = false,
    this.resolvedWithCatalogVersion,
    this.previousFiveStarName,
    this.wishesSincePreviousFiveStar,
    required this.createdAt,
  }) : _legacyResult = result,
       featuredStatus =
           featuredStatus ??
           (result == WishResult.offBanner
               ? FeaturedStatus.offBanner
               : (result == WishResult.featured ||
                         result == WishResult.guaranteed
                     ? FeaturedStatus.featured
                     : (result == WishResult.notApplicable
                           ? FeaturedStatus.notApplicable
                           : FeaturedStatus.unknown))),
       acquisitionContext =
           acquisitionContext ??
           (result == WishResult.offBanner
               ? AcquisitionContext.offBannerLoss
               : (result == WishResult.guaranteed
                     ? AcquisitionContext.guaranteed
                     : (result == WishResult.featured
                           ? AcquisitionContext.nonGuaranteedFeatured
                           : (result == WishResult.notApplicable
                                 ? AcquisitionContext.notApplicable
                                 : AcquisitionContext.unknown)))),
       radianceResolution =
           radianceResolution ?? RadianceResolution.notApplicable;

  /// Computed high-level result for backward compatibility with UI cards and dialogs.
  WishResult get result {
    switch (acquisitionContext) {
      case AcquisitionContext.offBannerLoss:
        return WishResult.offBanner;
      case AcquisitionContext.guaranteed:
        return WishResult.guaranteed;
      case AcquisitionContext.nonGuaranteedFeatured:
        return WishResult.featured;
      case AcquisitionContext.notApplicable:
        return WishResult.notApplicable;
      case AcquisitionContext.unknown:
        return _legacyResult ?? WishResult.unknown;
    }
  }

  bool get isFiveStar => rarity == 5;
  bool get isFourStar => rarity == 4;
  bool get isThreeStar => rarity == 3;

  Wish copyWith({
    GameId? gameId,
    String? id,
    String? accountId,
    String? externalWishId,
    DateTime? time,
    String? itemName,
    String? itemId,
    WishItemType? itemType,
    int? rarity,
    String? gachaType,
    BannerType? bannerType,
    String? bannerId,
    String? bannerName,
    WishSource? source,
    String? importSessionId,
    int? pity,
    int? fourStarPity,
    WishResult? result,
    FeaturedStatus? featuredStatus,
    AcquisitionContext? acquisitionContext,
    RadianceResolution? radianceResolution,
    bool? radianceReviewSuggested,
    int? resolvedWithCatalogVersion,
    ResolvedWishIdentity? resolvedIdentity,
    String? previousFiveStarName,
    int? wishesSincePreviousFiveStar,
    String? rawLang,
    DateTime? createdAt,
  }) {
    return Wish(
      gameId: gameId ?? this.gameId,
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      externalWishId: externalWishId ?? this.externalWishId,
      time: time ?? this.time,
      itemName: itemName ?? this.itemName,
      itemId: itemId ?? this.itemId,
      resolvedIdentity: resolvedIdentity ?? this.resolvedIdentity,
      itemType: itemType ?? this.itemType,
      rarity: rarity ?? this.rarity,
      gachaType: gachaType ?? this.gachaType,
      bannerType: bannerType ?? this.bannerType,
      bannerId: bannerId ?? this.bannerId,
      bannerName: bannerName ?? this.bannerName,
      source: source ?? this.source,
      importSessionId: importSessionId ?? this.importSessionId,
      pity: pity ?? this.pity,
      fourStarPity: fourStarPity ?? this.fourStarPity,
      rawLang: rawLang ?? this.rawLang,
      result:
          result ??
          (featuredStatus != null || acquisitionContext != null
              ? null
              : this.result),
      featuredStatus: featuredStatus ?? this.featuredStatus,
      acquisitionContext: acquisitionContext ?? this.acquisitionContext,
      radianceResolution: radianceResolution ?? this.radianceResolution,
      radianceReviewSuggested:
          radianceReviewSuggested ?? this.radianceReviewSuggested,
      resolvedWithCatalogVersion:
          resolvedWithCatalogVersion ?? this.resolvedWithCatalogVersion,
      previousFiveStarName: previousFiveStarName ?? this.previousFiveStarName,
      wishesSincePreviousFiveStar:
          wishesSincePreviousFiveStar ?? this.wishesSincePreviousFiveStar,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'gameId': gameId.storageKey,
    'id': id,
    'accountId': accountId,
    'externalWishId': externalWishId,
    'time': time.toIso8601String(),
    'itemName': itemName,
    'itemId': itemId,
    'rawItemId': rawItemId,
    'rawLang': rawLang,
    'canonicalItemId': resolvedIdentity?.canonicalItemId,
    'resolutionSource': resolvedIdentity?.resolutionSource.name,
    'itemType': itemType.name,
    'rarity': rarity,
    'gachaType': gachaType,
    'bannerType': bannerType.name,
    'bannerId': bannerId,
    'bannerName': bannerName,
    'source': source.name,
    'importSessionId': importSessionId,
    'pity': pity,
    'fourStarPity': fourStarPity,
    'result': result.name,
    'featuredStatus': featuredStatus.name,
    'acquisitionContext': acquisitionContext.name,
    'radianceResolution': radianceResolution.name,
    'radianceReviewSuggested': radianceReviewSuggested,
    'resolvedWithCatalogVersion': resolvedWithCatalogVersion,
    'previousFiveStarName': previousFiveStarName,
    'wishesSincePreviousFiveStar': wishesSincePreviousFiveStar,
    'createdAt': createdAt.toIso8601String(),
  };
}
