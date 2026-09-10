import '../../data/reference/banner_catalog.dart';
import '../models/wish.dart';
import '../models/pity_status.dart';

class RadianceStateResult {
  final RadianceState state;
  final int lossStreak;
  final int counter; // alias for backwards compatibility: counter => lossStreak
  final int max;
  final String description;

  const RadianceStateResult({
    required this.state,
    required this.lossStreak,
    int? counter,
    this.max = 3,
    required this.description,
  }) : counter = counter ?? lossStreak;
}

class RadianceCalculator {
  const RadianceCalculator();

  RadianceStateResult evaluateRadiance({
    required List<Wish> characterFiveStarsChronological,
    bool isCharacterEventBanner = true,
  }) {
    if (!isCharacterEventBanner) {
      return const RadianceStateResult(
        state: RadianceState.inactive,
        lossStreak: 0,
        max: 3,
        description:
            'Capturing Radiance applies exclusively to Character Event wishes.',
      );
    }

    if (characterFiveStarsChronological.isEmpty) {
      return const RadianceStateResult(
        state: RadianceState.unknown,
        lossStreak: 0,
        max: 3,
        description:
            'Insufficient history to ascertain Capturing Radiance state.',
      );
    }

    // Conservative tracking of consecutive 50/50 losses
    // Trace backward through 5★ character pulls from newest to oldest
    int consecutiveLosses = 0;
    for (int i = characterFiveStarsChronological.length - 1; i >= 0; i--) {
      final wish = characterFiveStarsChronological[i];

      // If the wish has already been resolved by the catalog/pity engine with versioning,
      // use its computed acquisition context. Otherwise resolve via BannerCatalog.
      final WishOutcome outcome;
      if (wish.resolvedWithCatalogVersion != null) {
        outcome = WishOutcome(
          featuredStatus: wish.featuredStatus,
          acquisitionContext: wish.acquisitionContext,
          radianceResolution: wish.radianceResolution,
          catalogVersion: wish.resolvedWithCatalogVersion!,
        );
      } else if (wish.acquisitionContext != AcquisitionContext.unknown) {
        outcome = WishOutcome(
          featuredStatus: wish.featuredStatus,
          acquisitionContext: wish.acquisitionContext,
          radianceResolution: wish.radianceResolution,
          catalogVersion: BannerCatalog.version,
        );
      } else {
        outcome = BannerCatalog.resolveOutcome(wish: wish);
      }

      if (outcome.acquisitionContext == AcquisitionContext.offBannerLoss) {
        consecutiveLosses++;
      } else if (outcome.acquisitionContext ==
          AcquisitionContext.nonGuaranteedFeatured) {
        // Won 50/50, resets loss streak
        break;
      } else if (outcome.acquisitionContext == AcquisitionContext.guaranteed) {
        // Guaranteed pull consumed guarantee; continue tracing prior 50/50 outcomes
        continue;
      } else if (outcome.featuredStatus == FeaturedStatus.unknown ||
          outcome.acquisitionContext == AcquisitionContext.unknown) {
        // Unresolvable pull in streak: never fabricate certainty
        return const RadianceStateResult(
          state: RadianceState.unknown,
          lossStreak: 0,
          max: 3,
          description: 'Cannot determine Capturing Radiance due to unresolvable 5★ pull.',
        );
      } else {
        continue;
      }
    }

    return RadianceStateResult(
      state: RadianceState.normal,
      lossStreak: consecutiveLosses,
      max: 3,
      description: consecutiveLosses > 0
          ? 'Consecutive 50/50 loss streak: $consecutiveLosses. Capturing Radiance may activate.'
          : '50/50 loss streak: 0 (Normal state).',
    );
  }
}
