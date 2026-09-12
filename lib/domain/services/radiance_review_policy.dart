import '../../data/reference/banner_catalog.dart';
import '../models/banner_type.dart';
import '../models/wish.dart';

/// Applies Gachy's conservative Capturing Radiance review policy to an
/// already-resolved chronological wish chain.
///
/// The game does not expose whether Capturing Radiance was triggered in wish
/// history. Gachy therefore asks the user only when a non-guaranteed featured
/// 5-star follows at least two loss/guarantee cycles. This policy is shared by
/// calculation and persisted-data reads so every screen receives the same
/// domain state.
class RadianceReviewPolicy {
  const RadianceReviewPolicy._();

  static List<Wish> apply(List<Wish> wishesChronologicalAscending) {
    var lossCycles = 0;
    final reviewed = <Wish>[];

    for (final wish in wishesChronologicalAscending) {
      final isCharacterEvent =
          wish.bannerType == BannerType.characterEvent ||
          wish.gachaType == '301' ||
          wish.gachaType == '400';
      if (!isCharacterEvent || wish.rarity != 5) {
        reviewed.add(wish.copyWith(radianceReviewSuggested: false));
        continue;
      }

      final isCandidate =
          wish.acquisitionContext == AcquisitionContext.nonGuaranteedFeatured &&
          wish.time.isAfter(BannerCatalog.capturingRadianceLaunchDate) &&
          lossCycles >= 2;

      reviewed.add(wish.copyWith(radianceReviewSuggested: isCandidate));

      if (wish.acquisitionContext == AcquisitionContext.offBannerLoss) {
        lossCycles++;
      } else if (wish.acquisitionContext ==
          AcquisitionContext.nonGuaranteedFeatured) {
        lossCycles = 0;
      }
    }

    return reviewed;
  }
}
