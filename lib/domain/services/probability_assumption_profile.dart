import 'dart:math' as math;

import '../models/pity_status.dart';
import '../models/planner_state_machine.dart';

/// Expresses the mathematical basis and certainty of an evaluated probability
enum ProbabilityCertainty {
  exactGuaranteed,
  stateModelDerived,
  assumptionBaseline;

  String get displayName {
    switch (this) {
      case ProbabilityCertainty.exactGuaranteed:
        return 'Garantizado Mecánico Exacto';
      case ProbabilityCertainty.stateModelDerived:
        return 'Probabilidad Modelada';
      case ProbabilityCertainty.assumptionBaseline:
        return 'Línea Base Asumida (50%)';
    }
  }
}

/// Explicit, versioned profile of empirical and official probability assumptions.
/// Clearly separates official mechanical rules from community empirical soft-pity curves
/// and modeled state-transition probabilities.
class ProbabilityAssumptionProfile {
  final String profileId;
  final String modelVersion;
  final String sourceDescription;

  // Official parameters
  final double characterBaseRate; // 0.006 (0.6%)
  final int characterHardPity; // 90
  final double weaponBaseRate; // 0.007 (0.7%)
  final int weaponHardPity; // 80
  final int weaponMaxFatePoints; // 1 (Genshin 5.0+)
  final double
  officialConsolidatedPromoRate; // 0.550 (55.0% consolidated promotional rate)

  // Empirical soft pity parameters (community-derived)
  final int characterSoftPityStart; // 74
  final double characterSoftPitySlope; // 0.06 per pull
  final int weaponSoftPityStart; // 63
  final double weaponSoftPitySlope; // 0.07 per pull

  // Modeled state-transition probabilities for Capturing Radiance
  // (Empirical community assumptions — NOT published by HoYoverse as individual-state exact truths)
  final double radianceNormalRate; // default: 0.55
  final double radianceSequence1Rate; // default: 0.75
  final double radianceSequence2Rate; // default: 1.00
  final double radianceUnknownBaselineRate; // default: 0.50 (conservative assumption baseline)

  const ProbabilityAssumptionProfile({
    this.profileId = 'community_empirical_v1',
    this.modelVersion = '5.0_radiance',
    this.sourceDescription = 'Official 5.0 mechanics with versioned empirical soft-pity distribution and community Radiance model',
    this.characterBaseRate = 0.006,
    this.characterHardPity = 90,
    this.weaponBaseRate = 0.007,
    this.weaponHardPity = 80,
    this.weaponMaxFatePoints = 1,
    this.officialConsolidatedPromoRate = 0.55,
    this.characterSoftPityStart = 74,
    this.characterSoftPitySlope = 0.06,
    this.weaponSoftPityStart = 63,
    this.weaponSoftPitySlope = 0.07,
    this.radianceNormalRate = 0.55,
    this.radianceSequence1Rate = 0.75,
    this.radianceSequence2Rate = 1.00,
    this.radianceUnknownBaselineRate = 0.50,
  });

  /// Evaluates state-dependent promotional character probability using this profile's assumptions.
  double promoProbabilityFor(CharacterPlannerState state) {
    if (state.guaranteeState == GuaranteeState.guaranteed) {
      return 1.0;
    }
    switch (state.radianceState) {
      case RadianceGuaranteedNextEligible():
        // Official mechanical rule: 3 consecutive losses guarantee Radiance on next eligible 5★
        return 1.0;
      case RadianceKnownSequence(step: final s):
        if (s >= 2) return radianceSequence2Rate;
        if (s == 1) return radianceSequence1Rate;
        return radianceNormalRate;
      case RadianceNormal():
        return radianceNormalRate;
      case RadianceHistoryUnknown():
        // Under incomplete history, do NOT fabricate 0.55.
        // Return conservative unboosted baseline with documented metadata.
        return radianceUnknownBaselineRate;
    }
  }

  /// Expresses the mathematical confidence / certainty level of the promo probability.
  /// Strictly reserves exactGuaranteed for official mechanical guarantees.
  ProbabilityCertainty promoProbabilityCertaintyFor(
    CharacterPlannerState state,
  ) {
    if (state.guaranteeState == GuaranteeState.guaranteed ||
        state.radianceState is RadianceGuaranteedNextEligible) {
      return ProbabilityCertainty.exactGuaranteed;
    }
    if (state.radianceState is RadianceHistoryUnknown) {
      return ProbabilityCertainty.assumptionBaseline;
    }
    return ProbabilityCertainty.stateModelDerived;
  }

  /// Marginal probability of pulling a 5-star on pull number [pullNumber] (1-indexed)
  /// given that no 5-star has been pulled yet in this cycle.
  double marginalProbability({
    required bool isWeapon,
    required int pullNumber,
  }) {
    final hardPity = isWeapon ? weaponHardPity : characterHardPity;
    if (pullNumber >= hardPity) return 1.0;
    if (pullNumber < 1) return 0.0;

    final softStart = isWeapon ? weaponSoftPityStart : characterSoftPityStart;
    final baseRate = isWeapon ? weaponBaseRate : characterBaseRate;
    final slope = isWeapon ? weaponSoftPitySlope : characterSoftPitySlope;

    if (pullNumber < softStart) {
      return baseRate;
    } else {
      final excess = pullNumber - softStart + 1;
      return math.min(1.0, baseRate + (excess * slope));
    }
  }

  /// Computes the discrete Probability Mass Function (PMF) of exact pull count
  /// to get the next 5-star starting from [currentPity].
  /// Returns a list of probabilities where index `k` corresponds to taking `k` pulls.
  List<double> computeSingleFiveStarPmf({
    required bool isWeapon,
    required int currentPity,
  }) {
    final hardPity = isWeapon ? weaponHardPity : characterHardPity;
    final remainingPulls = math.max(1, hardPity - currentPity);
    final pmf = List<double>.filled(remainingPulls + 1, 0.0);

    double survival = 1.0;
    for (int k = 1; k <= remainingPulls; k++) {
      final actualPullNumber = currentPity + k;
      final p = marginalProbability(
        isWeapon: isWeapon,
        pullNumber: actualPullNumber,
      );
      final probPullHere = survival * p;
      pmf[k] = probPullHere;
      survival *= (1.0 - p);
      if (survival <= 0.0) break;
    }

    // Normalize so sum equals 1.0
    double sum = pmf.fold(0.0, (a, b) => a + b);
    if (sum > 0) {
      for (int i = 1; i <= remainingPulls; i++) {
        pmf[i] /= sum;
      }
    }
    return pmf;
  }

  /// Discrete convolution of two probability mass functions: (A * B)[k] = sum_j A[j] * B[k - j]
  static List<double> convolvePmf(List<double> a, List<double> b) {
    if (a.isEmpty) return b;
    if (b.isEmpty) return a;
    final resultLength = a.length + b.length - 1;
    final result = List<double>.filled(resultLength, 0.0);

    for (int i = 0; i < a.length; i++) {
      if (a[i] == 0.0) continue;
      for (int j = 0; j < b.length; j++) {
        if (b[j] == 0.0) continue;
        result[i + j] += a[i] * b[j];
      }
    }
    return result;
  }

  /// Computes the Cumulative Distribution Function (CDF) from a PMF
  static List<double> cdfFromPmf(List<double> pmf) {
    final cdf = List<double>.filled(pmf.length, 0.0);
    double running = 0.0;
    for (int i = 0; i < pmf.length; i++) {
      running += pmf[i];
      cdf[i] = math.min(1.0, running);
    }
    return cdf;
  }

  /// Finds the smallest number of pulls where the cumulative probability reaches [targetProbability].
  static int quantileFromCdf(List<double> cdf, double targetProbability) {
    for (int k = 0; k < cdf.length; k++) {
      if (cdf[k] >= targetProbability) {
        return k;
      }
    }
    return cdf.isNotEmpty ? cdf.length - 1 : 0;
  }

  /// Computes the expected (average) pulls from a PMF: sum(k * PMF[k])
  static double expectedFromPmf(List<double> pmf) {
    double exp = 0.0;
    for (int k = 0; k < pmf.length; k++) {
      exp += k * pmf[k];
    }
    return exp;
  }

  /// Computes a weighted mixture of multiple PMFs: Mix[k] = sum_i (w_i * PMF_i[k])
  static List<double> mixPmfs(
    List<({double weight, List<double> pmf})> weightedPmfs,
  ) {
    if (weightedPmfs.isEmpty) return const [];
    int maxLen = 0;
    for (final item in weightedPmfs) {
      if (item.pmf.length > maxLen) {
        maxLen = item.pmf.length;
      }
    }
    if (maxLen == 0) return const [];
    final result = List<double>.filled(maxLen, 0.0);
    double totalWeight = 0.0;
    for (final item in weightedPmfs) {
      if (item.weight <= 0.0 || item.pmf.isEmpty) continue;
      totalWeight += item.weight;
      for (int k = 0; k < item.pmf.length; k++) {
        result[k] += item.weight * item.pmf[k];
      }
    }
    if (totalWeight > 0.0 && (totalWeight - 1.0).abs() > 1e-9) {
      for (int k = 0; k < result.length; k++) {
        result[k] /= totalWeight;
      }
    }
    return result;
  }
}
