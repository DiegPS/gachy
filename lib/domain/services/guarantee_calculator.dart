import '../../data/reference/banner_catalog.dart';
import '../models/wish.dart';
import '../models/banner_type.dart';
import '../models/pity_status.dart';

class GuaranteeCalculator {
  const GuaranteeCalculator();

  /// Determines guarantee status based on chronological wishes.
  /// If history is incomplete, has unresolvable 5★ characters, or no 5★ was pulled,
  /// returns GuaranteeState.unknown rather than fabricating certainty.
  GuaranteeState determineGuaranteeState({
    required List<Wish> wishesChronologicalAscending,
    required BannerType bannerType,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    if (bannerType != BannerType.characterEvent) {
      return GuaranteeState.unknown;
    }

    final fiveStars = wishesChronologicalAscending
        .where(
          (w) =>
              (w.bannerType == BannerType.characterEvent ||
                  w.gachaType == '301' ||
                  w.gachaType == '400') &&
              w.rarity == 5,
        )
        .toList();

    if (fiveStars.isEmpty) {
      // No 5-star pulled in this dataset: cannot determine guarantee
      return GuaranteeState.unknown;
    }

    GuaranteeState currentGuarantee = GuaranteeState.unknown;

    for (final wish in fiveStars) {
      final outcome = BannerCatalog.resolveOutcome(
        wish: wish,
        priorGuarantee: currentGuarantee,
        region: region,
        server: server,
        uid: uid,
      );

      if (outcome.acquisitionContext == AcquisitionContext.offBannerLoss) {
        currentGuarantee = GuaranteeState.guaranteed;
      } else if (outcome.featuredStatus == FeaturedStatus.featured) {
        currentGuarantee = GuaranteeState.notGuaranteed;
      } else {
        // If an item is unresolvable against the catalog, strictly unknown
        currentGuarantee = GuaranteeState.unknown;
      }
    }

    return currentGuarantee;
  }
}
