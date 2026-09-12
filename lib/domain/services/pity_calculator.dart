import '../../data/reference/banner_catalog.dart';
import '../games/game_id.dart';
import '../models/wish.dart';
import '../models/banner_type.dart';
import '../models/pity_status.dart';
import 'radiance_review_policy.dart';

class PityCalculationResult {
  final int currentPity;
  final int fourStarPity;
  final bool isHistoryComplete;
  final GuaranteeState currentGuarantee;
  final List<Wish> wishesWithCalculatedPity;

  const PityCalculationResult({
    required this.currentPity,
    required this.fourStarPity,
    required this.isHistoryComplete,
    this.currentGuarantee = GuaranteeState.unknown,
    required this.wishesWithCalculatedPity,
  });
}

class PityCalculator {
  const PityCalculator();

  /// Calculates pity across a chronological list of wishes for a specific banner category.
  /// Concurrent Character Event banners (gachaType 301 and 400) share the same pity chain.
  PityCalculationResult calculatePityChain({
    required List<Wish> wishesChronologicalAscending,
    required BannerType bannerType,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    // Filter to wishes belonging to this banner category
    final relevantWishes = wishesChronologicalAscending.where((w) {
      if (bannerType == BannerType.characterEvent) {
        return w.bannerType == BannerType.characterEvent ||
            w.gachaType == '301' ||
            w.gachaType == '400';
      }
      return w.bannerType == bannerType;
    }).toList();

    if (relevantWishes.isEmpty) {
      return const PityCalculationResult(
        currentPity: 0,
        fourStarPity: 0,
        isHistoryComplete: true,
        currentGuarantee: GuaranteeState.unknown,
        wishesWithCalculatedPity: [],
      );
    }

    int fiveStarPityCounter = 0;
    int fourStarPityCounter = 0;
    int hasEncounteredFiveStarCount = 0;
    final List<Wish> updatedWishes = [];
    String? lastFiveStarName;
    int wishesSinceLastFiveStar = 0;
    GuaranteeState currentGuarantee = GuaranteeState.unknown;

    for (final wish in relevantWishes) {
      fiveStarPityCounter++;
      fourStarPityCounter++;
      wishesSinceLastFiveStar++;

      if (wish.rarity == 5) {
        hasEncounteredFiveStarCount++;

        var outcome = wish.gameId == GameId.genshinImpact
            ? BannerCatalog.resolveOutcome(
                wish: wish,
                priorGuarantee: currentGuarantee,
                region: region,
                server: server,
                uid: uid,
              )
            : _safeCrossGameOutcome(wish);

        // A catalog can prove that an item was featured while the first
        // visible pull still lacks the guarantee state that preceded it. In
        // that one ambiguous case, preserve an explicit user answer already
        // stored in the legacy result column. This is intentionally narrower
        // than trusting imported results: the catalog remains authoritative
        // for whether the item was actually featured/off-banner.
        if (outcome.featuredStatus == FeaturedStatus.featured &&
            outcome.acquisitionContext == AcquisitionContext.unknown &&
            (wish.acquisitionContext == AcquisitionContext.guaranteed ||
                wish.acquisitionContext ==
                    AcquisitionContext.nonGuaranteedFeatured)) {
          outcome = WishOutcome(
            featuredStatus: outcome.featuredStatus,
            acquisitionContext: wish.acquisitionContext,
            radianceResolution: outcome.radianceResolution,
            catalogVersion: outcome.catalogVersion,
            resolvedIdentity: outcome.resolvedIdentity,
            diagnostic: outcome.diagnostic,
          );
        }

        final hasPersistedRadianceAnswer =
            wish.radianceResolution == RadianceResolution.confirmed ||
            wish.radianceResolution == RadianceResolution.notTriggered;
        final isRadianceEligible =
            wish.gameId == GameId.genshinImpact &&
            outcome.acquisitionContext ==
                AcquisitionContext.nonGuaranteedFeatured &&
            wish.time.isAfter(BannerCatalog.capturingRadianceLaunchDate);
        final effectiveRadianceResolution =
            isRadianceEligible && hasPersistedRadianceAnswer
            ? wish.radianceResolution
            : isRadianceEligible
            ? RadianceResolution.possible
            : outcome.acquisitionContext == AcquisitionContext.unknown
            ? RadianceResolution.unknown
            : RadianceResolution.notApplicable;

        if (outcome.acquisitionContext == AcquisitionContext.offBannerLoss) {
          currentGuarantee = GuaranteeState.guaranteed;
        } else if (outcome.acquisitionContext ==
                AcquisitionContext.guaranteed ||
            outcome.acquisitionContext ==
                AcquisitionContext.nonGuaranteedFeatured) {
          currentGuarantee = GuaranteeState.notGuaranteed;
        } else if (outcome.featuredStatus == FeaturedStatus.featured) {
          // Even if prior acquisition context is unknown (e.g. first 5★ in history),
          // pulling a featured promotional 5★ resets the subsequent state to 50/50.
          currentGuarantee = GuaranteeState.notGuaranteed;
        } else {
          // Unknown item or unresolvable banner: maintain unknown guarantee
          currentGuarantee = GuaranteeState.unknown;
        }

        final calculatedWish = wish.copyWith(
          pity: fiveStarPityCounter,
          fourStarPity: fourStarPityCounter,
          result: wish.result, // will use getter from acquisitionContext
          featuredStatus: outcome.featuredStatus,
          acquisitionContext: outcome.acquisitionContext,
          radianceResolution: effectiveRadianceResolution,
          radianceReviewSuggested: false,
          resolvedWithCatalogVersion: outcome.catalogVersion,
          resolvedIdentity: outcome.resolvedIdentity,
          previousFiveStarName: lastFiveStarName,
          wishesSincePreviousFiveStar: wishesSinceLastFiveStar,
        );
        updatedWishes.add(calculatedWish);

        lastFiveStarName = wish.itemName;
        fiveStarPityCounter = 0;
        wishesSinceLastFiveStar = 0;
        // In Genshin, pulling a 5★ does NOT reset 4★ pity counter
      } else if (wish.rarity == 4) {
        final calculatedWish = wish.copyWith(
          pity: fiveStarPityCounter,
          fourStarPity: fourStarPityCounter,
        );
        updatedWishes.add(calculatedWish);
        fourStarPityCounter = 0;
      } else {
        updatedWishes.add(
          wish.copyWith(
            pity: fiveStarPityCounter,
            fourStarPity: fourStarPityCounter,
          ),
        );
      }
    }

    // If no 5★ has ever been recorded in this history, the true starting pity is unknown
    // (the current pity is visible, but true pity is at least visible pity)
    final isComplete = hasEncounteredFiveStarCount > 0;

    return PityCalculationResult(
      currentPity: fiveStarPityCounter,
      fourStarPity: fourStarPityCounter,
      isHistoryComplete: isComplete,
      currentGuarantee: currentGuarantee,
      wishesWithCalculatedPity: RadianceReviewPolicy.apply(updatedWishes),
    );
  }

  WishOutcome _safeCrossGameOutcome(Wish wish) {
    final isStandard = switch (wish.bannerType) {
      BannerType.hsrStandard ||
      BannerType.hsrDeparture ||
      BannerType.zzzStable ||
      BannerType.zzzBangboo => true,
      _ => false,
    };
    final explicitContext = wish.acquisitionContext;
    final hasExplicitAnswer =
        explicitContext == AcquisitionContext.offBannerLoss ||
        explicitContext == AcquisitionContext.guaranteed ||
        explicitContext == AcquisitionContext.nonGuaranteedFeatured;
    final featuredStatus = switch (explicitContext) {
      AcquisitionContext.offBannerLoss => FeaturedStatus.offBanner,
      AcquisitionContext.guaranteed ||
      AcquisitionContext.nonGuaranteedFeatured => FeaturedStatus.featured,
      _ => FeaturedStatus.unknown,
    };
    return WishOutcome(
      featuredStatus: isStandard
          ? FeaturedStatus.notApplicable
          : featuredStatus,
      acquisitionContext: isStandard
          ? AcquisitionContext.notApplicable
          : hasExplicitAnswer
          ? explicitContext
          : AcquisitionContext.unknown,
      radianceResolution: RadianceResolution.notApplicable,
      catalogVersion: 0,
      diagnostic: isStandard
          ? 'The pool has no featured win/loss state.'
          : hasExplicitAnswer
          ? 'The outcome was classified from an explicit user answer.'
          : 'Featured metadata is not available for this game and pool.',
    );
  }
}
