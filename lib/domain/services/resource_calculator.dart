import '../models/resource_state.dart';
import '../models/resource_summary.dart';

/// Pure calculation engine for currency conversions and usable wishes.
class ResourceCalculator {
  const ResourceCalculator();

  /// Calculates derived resource summary adhering to standard Genshin Impact conversion rates:
  /// - 160 Primogems = 1 Wish
  /// - 5 Masterless Starglitter = 1 Intertwined Fate
  /// - 1 Genesis Crystal = 1 Primogem (160 Crystals = 1 Wish)
  ResourceSummary calculateSummary(
    ResourceState resources, {
    bool countStarglitter = false,
    bool countGenesisCrystals = false,
  }) {
    return ResourceSummary.fromResources(
      resources,
      countStarglitter: countStarglitter,
      countGenesisCrystals: countGenesisCrystals,
    );
  }
}
