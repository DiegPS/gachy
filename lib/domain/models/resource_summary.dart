import 'resource_state.dart';

/// Presentation and calculation model representing unified derived resource metrics.
/// All widgets consuming resources must derive from this single source of truth.
class ResourceSummary {
  final ResourceState rawResources;

  /// Immediately executable wishes: (primogems ~/ 160) + intertwinedFates
  final int executableWishes;

  /// Primogems converted to whole wishes (primogems ~/ 160)
  final int primogemsAsWishes;

  /// Remainder primogems after converting to full wishes (primogems % 160)
  final int primogemRemainder;

  /// Exact fractional wishes (primogems / 160.0)
  final double primogemsExactWishes;

  /// Raw Intertwined Fates directly usable for limited banners
  final int intertwinedFates;

  /// Raw Acquaint Fates for standard banner
  final int acquaintFates;

  /// Raw Masterless Starglitter
  final int starglitter;

  /// Additional fates purchasable with starglitter (starglitter ~/ 5)
  final int potentialStarglitterWishes;

  /// Remainder starglitter after purchasing fates (starglitter % 5)
  final int starglitterRemainder;

  /// Potential wishes if starglitter is converted: executableWishes + potentialStarglitterWishes
  final int potentialWishesWithStarglitter;

  /// Raw Genesis Crystals
  final int genesisCrystals;

  /// Wishes purchasable with genesis crystals (genesisCrystals ~/ 160)
  final int potentialGenesisCrystalWishes;

  /// Remainder genesis crystals (genesisCrystals % 160)
  final int genesisCrystalRemainder;

  /// All potential wishes if starglitter and genesis crystals are converted
  final int totalPotentialWishes;

  const ResourceSummary({
    required this.rawResources,
    required this.executableWishes,
    required this.primogemsAsWishes,
    required this.primogemRemainder,
    required this.primogemsExactWishes,
    required this.intertwinedFates,
    required this.acquaintFates,
    required this.starglitter,
    required this.potentialStarglitterWishes,
    required this.starglitterRemainder,
    required this.potentialWishesWithStarglitter,
    required this.genesisCrystals,
    required this.potentialGenesisCrystalWishes,
    required this.genesisCrystalRemainder,
    required this.totalPotentialWishes,
  });

  factory ResourceSummary.fromResources(
    ResourceState res, {
    bool countStarglitter = false,
    bool countGenesisCrystals = false,
  }) {
    final primoWishes = res.primogems ~/ 160;
    final primoRem = res.primogems % 160;
    final primoExact = res.primogems / 160.0;
    final baseExecutable = primoWishes + res.intertwinedFates;

    final starWishes = res.starglitter ~/ 5;
    final starRem = res.starglitter % 5;
    final withStar = baseExecutable + starWishes;

    final crystalWishes = res.genesisCrystals ~/ 160;
    final crystalRem = res.genesisCrystals % 160;

    int effectiveWishes = baseExecutable;
    if (countStarglitter) effectiveWishes += starWishes;
    if (countGenesisCrystals) effectiveWishes += crystalWishes;

    return ResourceSummary(
      rawResources: res,
      executableWishes: effectiveWishes,
      primogemsAsWishes: primoWishes,
      primogemRemainder: primoRem,
      primogemsExactWishes: primoExact,
      intertwinedFates: res.intertwinedFates,
      acquaintFates: res.acquaintFates,
      starglitter: res.starglitter,
      potentialStarglitterWishes: starWishes,
      starglitterRemainder: starRem,
      potentialWishesWithStarglitter: withStar,
      genesisCrystals: res.genesisCrystals,
      potentialGenesisCrystalWishes: crystalWishes,
      genesisCrystalRemainder: crystalRem,
      totalPotentialWishes: baseExecutable + starWishes + crystalWishes,
    );
  }
}
