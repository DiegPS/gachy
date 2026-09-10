import '../../data/reference/banner_catalog.dart';
import '../models/wish.dart';
import '../models/banner_type.dart';
import '../models/pity_status.dart';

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
    int radianceLossStreak = 0;

    for (final wish in relevantWishes) {
      fiveStarPityCounter++;
      fourStarPityCounter++;
      wishesSinceLastFiveStar++;

      if (wish.rarity == 5) {
        hasEncounteredFiveStarCount++;

        final outcome = BannerCatalog.resolveOutcome(
          wish: wish,
          priorGuarantee: currentGuarantee,
          region: region,
          server: server,
          uid: uid,
        );

        final hasPersistedRadianceAnswer =
            wish.radianceResolution == RadianceResolution.confirmed ||
            wish.radianceResolution == RadianceResolution.notTriggered;
        final isRadianceEligible =
            outcome.acquisitionContext ==
                AcquisitionContext.nonGuaranteedFeatured &&
            wish.time.isAfter(BannerCatalog.capturingRadianceLaunchDate);
        final isRadianceConfirmationCandidate =
            isRadianceEligible && radianceLossStreak >= 2;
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
          radianceReviewSuggested: isRadianceConfirmationCandidate,
          resolvedWithCatalogVersion: outcome.catalogVersion,
          resolvedIdentity: outcome.resolvedIdentity,
          previousFiveStarName: lastFiveStarName,
          wishesSincePreviousFiveStar: wishesSinceLastFiveStar,
        );
        updatedWishes.add(calculatedWish);

        if (outcome.acquisitionContext == AcquisitionContext.offBannerLoss) {
          radianceLossStreak++;
        } else if (outcome.acquisitionContext ==
            AcquisitionContext.nonGuaranteedFeatured) {
          radianceLossStreak = 0;
        }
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
      wishesWithCalculatedPity: updatedWishes,
    );
  }
}
