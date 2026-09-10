/// Outcome dimensions for 5★ wish evaluation according to Phase 3.2.1 specifications.
/// Separates the promotional status of an item, how it was acquired in the pity chain,
/// and its Capturing Radiance resolution into distinct, non-overloaded types.
library;

import 'resolved_wish_identity.dart';

enum FeaturedStatus {
  /// The item is the featured promotional item on the banner at the time of the pull.
  featured,

  /// The item belongs to the standard pool and is not featured on this banner (an off-banner pull).
  offBanner,

  /// The item could not be classified definitively with available reference data.
  unknown,

  /// The banner does not feature promotional items (e.g. Standard Wish, Beginner Wish).
  notApplicable;

  String get displayName {
    switch (this) {
      case FeaturedStatus.featured:
        return 'Featured';
      case FeaturedStatus.offBanner:
        return 'Off-banner';
      case FeaturedStatus.unknown:
        return 'Unknown';
      case FeaturedStatus.notApplicable:
        return 'Standard';
    }
  }
}

enum AcquisitionContext {
  /// Acquired with 100% certainty via a previously consumed guarantee (a known prior off-banner loss).
  guaranteed,

  /// Acquired from a known non-guaranteed state (a genuine 50/50 win).
  nonGuaranteedFeatured,

  /// An off-banner standard item pulled on an event banner (a 50/50 loss).
  offBannerLoss,

  /// Acquisition context cannot be proven from visible history (e.g. first pull is featured, but prior guarantee state is unrecorded).
  unknown,

  /// Banners without guarantee/50-50 mechanics (Standard Wish, Beginner).
  notApplicable;

  String get displayName {
    switch (this) {
      case AcquisitionContext.guaranteed:
        return 'Guaranteed';
      case AcquisitionContext.nonGuaranteedFeatured:
        return 'Won 50/50';
      case AcquisitionContext.offBannerLoss:
        return 'Lost 50/50';
      case AcquisitionContext.unknown:
        return 'Unknown';
      case AcquisitionContext.notApplicable:
        return 'N/A';
    }
  }
}

enum RadianceResolution {
  /// Confirmed activation of Capturing Radiance (deterministically proven).
  confirmed,

  /// The user confirmed that the eligible pull used the normal gold animation.
  notTriggered,

  /// An ordinary non-guaranteed featured win occurring in Version 5.0+ where Radiance could have been the trigger or normal 50%.
  possible,

  /// Not applicable (pre-5.0 pulls, guaranteed pulls, off-banner losses, or standard banner).
  notApplicable,

  /// Ambiguous or incomplete history prevents evaluating Radiance.
  unknown;

  String get displayName {
    switch (this) {
      case RadianceResolution.confirmed:
        return 'Confirmed Radiance';
      case RadianceResolution.notTriggered:
        return 'Normal 50/50 (user confirmed)';
      case RadianceResolution.possible:
        return 'Normal / Possible Radiance';
      case RadianceResolution.notApplicable:
        return 'N/A';
      case RadianceResolution.unknown:
        return 'Unknown';
    }
  }
}

/// Consolidated derived outcome model produced by WishOutcomeResolver.
class WishOutcome {
  final FeaturedStatus featuredStatus;
  final AcquisitionContext acquisitionContext;
  final RadianceResolution radianceResolution;
  final int catalogVersion;
  final ResolvedWishIdentity? resolvedIdentity;
  final String? diagnostic;

  const WishOutcome({
    required this.featuredStatus,
    required this.acquisitionContext,
    required this.radianceResolution,
    required this.catalogVersion,
    this.resolvedIdentity,
    this.diagnostic,
  });

  static const WishOutcome notApplicable = WishOutcome(
    featuredStatus: FeaturedStatus.notApplicable,
    acquisitionContext: AcquisitionContext.notApplicable,
    radianceResolution: RadianceResolution.notApplicable,
    catalogVersion: 0,
  );

  static const WishOutcome unknown = WishOutcome(
    featuredStatus: FeaturedStatus.unknown,
    acquisitionContext: AcquisitionContext.unknown,
    radianceResolution: RadianceResolution.unknown,
    catalogVersion: 0,
  );
}
