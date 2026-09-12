import 'dart:math' as math;

import '../models/wish.dart';
import '../models/planner_target.dart';
import '../models/resource_state.dart';
import '../models/pity_status.dart';
import '../models/income_source.dart';
import '../models/planner_state_machine.dart';
import '../models/weapon_fate_state.dart';
import 'probability_assumption_profile.dart';

class ScenarioPulls {
  final int expected;
  final int safe;
  final int badLuck;
  final int worstCase;
  final double expectedProbability;
  final double safeProbability;
  final double badLuckProbability;
  final double worstCaseProbability;

  const ScenarioPulls({
    required this.expected,
    required this.safe,
    required this.badLuck,
    required this.worstCase,
    this.expectedProbability = 0.50,
    this.safeProbability = 0.80,
    this.badLuckProbability = 0.95,
    this.worstCaseProbability = 1.00,
  });

  String get safeProbabilityPercentage =>
      '${(safeProbability * 100).toStringAsFixed(1)}%';
  String get badLuckProbabilityPercentage =>
      '${(badLuckProbability * 100).toStringAsFixed(1)}%';
}

class ChronologySchedule {
  final bool isValid;
  final String? conflictMessage;
  final List<DateTime> executionTimes;

  const ChronologySchedule({
    required this.isValid,
    this.conflictMessage,
    required this.executionTimes,
  });
}

/// Evaluates whether a non-decreasing execution schedule t_1 <= t_2 <= ... <= t_n exists
/// where availableFrom_i <= t_i <= deadline_i and t_i >= now.
/// Computes the backward latest-execution schedule:
/// t_n = deadline_n
/// t_{i-1} = min(deadline_{i-1}, t_i)
ChronologySchedule computeFeasibleChronologySchedule(
  List<PlannerTarget> sortedTargets, {
  required DateTime now,
}) {
  if (sortedTargets.isEmpty) {
    return const ChronologySchedule(isValid: true, executionTimes: []);
  }

  for (final target in sortedTargets) {
    if (target.deadline.isBefore(now) ||
        target.deadline.isBefore(target.availableFrom)) {
      return ChronologySchedule(
        isValid: false,
        conflictMessage:
            'Target "${target.name}" has expired or has an invalid date range.',
        executionTimes: const [],
      );
    }
  }

  // 1. Direct pairwise precedence check
  for (int i = 0; i < sortedTargets.length; i++) {
    for (int j = i + 1; j < sortedTargets.length; j++) {
      final tA = sortedTargets[i];
      final tB = sortedTargets[j];
      if (tB.deadline.isBefore(tA.availableFrom)) {
        return ChronologySchedule(
          isValid: false,
          conflictMessage:
              'Target "${tB.name}" (${tB.deadline.toIso8601String().substring(0, 10)}) expires before preceding target "${tA.name}" starts (${tA.availableFrom.toIso8601String().substring(0, 10)}). Please adjust the execution order.',
          executionTimes: const [],
        );
      }
    }
  }

  final n = sortedTargets.length;
  final executionTimes = List<DateTime>.filled(
    n,
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );

  // Backward latest-execution schedule:
  DateTime latestPossible = sortedTargets[n - 1].deadline;
  executionTimes[n - 1] = latestPossible;

  for (int i = n - 2; i >= 0; i--) {
    final target = sortedTargets[i];
    final nextTime = executionTimes[i + 1];
    if (target.deadline.isBefore(nextTime)) {
      latestPossible = target.deadline;
    } else {
      latestPossible = nextTime;
    }
    executionTimes[i] = latestPossible;
  }

  // Forward validation: check availableFrom_i <= t_i and now <= t_i
  for (int i = 0; i < n; i++) {
    final target = sortedTargets[i];
    final tI = executionTimes[i];

    if (tI.isBefore(target.availableFrom)) {
      final subsequent = i < n - 1
          ? sortedTargets[i + 1].name
          : 'subsequent target';
      return ChronologySchedule(
        isValid: false,
        conflictMessage:
            'Target "${target.name}" is scheduled at ${tI.toIso8601String().substring(0, 10)} which is before its availability starts at ${target.availableFrom.toIso8601String().substring(0, 10)} due to subsequent target "$subsequent" deadline.',
        executionTimes: executionTimes,
      );
    }
  }

  return ChronologySchedule(isValid: true, executionTimes: executionTimes);
}

class TargetPlanResult {
  final PlannerTarget target;
  final ScenarioPulls pullsNeeded;
  final int cumulativeWishesNeededWorstCase;
  final int cumulativeExpectedPulls;
  final int projectedAvailableWishes;
  final int currentExecutableWishes;
  final int projectedIncomeWishes;
  final TargetFeasibility feasibility;
  final String verdictTitle;
  final String verdictDescription;
  final int shortfall;
  final int shortfallExpected;
  final bool isChronologyValid;
  final String? chronologyConflictMessage;
  final bool isExpired;

  // State distribution resulting from evaluating this target
  final StateDistribution stateDistributionAfter;

  /// Chance of obtaining the selected item conditional on finishing this attempt.
  double get attemptSuccessProbability => stateDistributionAfter.branches
      .where((branch) => branch.targetAcquired)
      .fold<double>(0, (sum, branch) => sum + branch.probability);

  // Deterministic state after worst-case evaluation
  final CharacterPlannerState characterStateAfterWorstCase;
  final WeaponPlannerState weaponStateAfterWorstCase;

  // Phase 4.0.1: explicit probability certainty and ledger tracking
  final ProbabilityCertainty probabilityCertainty;
  final ResourceLedger? ledgerAfter;

  const TargetPlanResult({
    required this.target,
    required this.pullsNeeded,
    required this.cumulativeWishesNeededWorstCase,
    required this.cumulativeExpectedPulls,
    required this.projectedAvailableWishes,
    required this.currentExecutableWishes,
    required this.projectedIncomeWishes,
    required this.feasibility,
    required this.verdictTitle,
    required this.verdictDescription,
    this.shortfall = 0,
    this.shortfallExpected = 0,
    this.isChronologyValid = true,
    this.chronologyConflictMessage,
    this.isExpired = false,
    required this.stateDistributionAfter,
    required this.characterStateAfterWorstCase,
    required this.weaponStateAfterWorstCase,
    this.probabilityCertainty = ProbabilityCertainty.stateModelDerived,
    this.ledgerAfter,
  });
}

class PlannerSimulationResult {
  final List<TargetPlanResult> targetResults;
  final int totalCurrentWishes;
  final int totalProjectedIncomeWishes;
  final int totalAvailableWishes;
  final int totalWorstCaseWishesNeeded;
  final int totalExpectedWishesNeeded;
  final int queueSafePulls;
  final double queueSafeProbability;
  final int queueBadLuckPulls;
  final double queueBadLuckProbability;
  final bool areAllTargetsSafe;
  final bool isChronologyValid;
  final String? chronologyErrorMessage;
  final String overallPlanVerdict;

  bool get isExpectedBudgetCovered =>
      isChronologyValid &&
      targetResults.every(
        (result) =>
            result.projectedAvailableWishes >= result.cumulativeExpectedPulls,
      );

  const PlannerSimulationResult({
    required this.targetResults,
    required this.totalCurrentWishes,
    required this.totalProjectedIncomeWishes,
    required this.totalAvailableWishes,
    required this.totalWorstCaseWishesNeeded,
    required this.totalExpectedWishesNeeded,
    required this.queueSafePulls,
    required this.queueSafeProbability,
    required this.queueBadLuckPulls,
    required this.queueBadLuckProbability,
    required this.areAllTargetsSafe,
    this.isChronologyValid = true,
    this.chronologyErrorMessage,
    required this.overallPlanVerdict,
  });
}

class PlannerEngine {
  final ProbabilityAssumptionProfile profile;

  const PlannerEngine({this.profile = const ProbabilityAssumptionProfile()});

  /// Backward-compatible single-copy pull calculator
  ScenarioPulls calculatePullsForSingleCopy({
    required bool isWeapon,
    required int currentPity,
    required GuaranteeState guaranteeState,
  }) {
    final now = DateTime(2026, 9, 6);
    const synthCanonicalId = 'single_copy_synth_id';
    const synthBannerId = 'single_copy_banner_id';
    final target = PlannerTarget(
      id: 'temp_single_copy',
      accountId: 'temp',
      name: 'Single Copy Target',
      canonicalItemId: isWeapon && guaranteeState == GuaranteeState.guaranteed
          ? synthCanonicalId
          : null,
      bannerInstanceId: isWeapon ? synthBannerId : null,
      itemType: isWeapon ? WishItemType.weapon : WishItemType.character,
      currentCopies: 0,
      desiredCopies: 1,
      priority: TargetPriority.hardLock,
      availableFrom: now,
      deadline: now.add(const Duration(days: 21)),
    );
    final charState = CharacterPlannerState(
      currentPity: isWeapon ? 0 : currentPity,
      guaranteeState: guaranteeState,
    );
    final weaponState = WeaponPlannerState(
      currentPity: isWeapon ? currentPity : 0,
      fatePoints: guaranteeState == GuaranteeState.guaranteed ? 1 : 0,
      isCurrentBannerScope: true,
      epitomizedTargetItemId: guaranteeState == GuaranteeState.guaranteed
          ? synthCanonicalId
          : null,
      currentWeaponBannerInstanceId: synthBannerId,
    );
    return calculatePullsForTarget(
      target: target,
      characterState: charState,
      weaponState: weaponState,
    );
  }

  /// Evaluates scenario pulls for a target using versioned empirical soft-pity distributions
  /// and official mechanical guarantees without artificial clamping.
  ScenarioPulls calculatePullsForTarget({
    required PlannerTarget target,
    CharacterPlannerState? characterState,
    WeaponPlannerState? weaponState,
    int? currentPity,
    GuaranteeState? guaranteeState,
  }) {
    final isWeapon = target.itemType.name == 'weapon';
    final effectiveCharState =
        characterState ??
        CharacterPlannerState(
          currentPity: isWeapon ? 0 : (currentPity ?? 0),
          guaranteeState: guaranteeState ?? GuaranteeState.notGuaranteed,
        );
    final effectiveWeaponState =
        weaponState ??
        WeaponPlannerState(
          currentPity: isWeapon ? (currentPity ?? 0) : 0,
          fatePoints: guaranteeState == GuaranteeState.guaranteed ? 1 : 0,
          isCurrentBannerScope: true,
        );

    final copiesNeeded = target.copiesNeeded;

    // If target is already owned at desired constellation/refinement
    if (copiesNeeded <= 0) {
      return const ScenarioPulls(
        expected: 0,
        safe: 0,
        badLuck: 0,
        worstCase: 0,
        expectedProbability: 1.0,
        safeProbability: 1.0,
        badLuckProbability: 1.0,
        worstCaseProbability: 1.0,
      );
    }

    final int resolvedPity = isWeapon
        ? effectiveWeaponState.currentPity
        : effectiveCharState.currentPity;
    final int hardPity = isWeapon
        ? profile.weaponHardPity
        : profile.characterHardPity;
    final int effectiveRemainingFirst = math
        .max(0, hardPity - resolvedPity)
        .toInt();

    // ==========================================
    // 1. ONE SHOT Priority (1 single pity cycle)
    // ==========================================
    if (target.priority == TargetPriority.oneShot) {
      final int worst = effectiveRemainingFirst;
      final pmf1 = profile.computeSingleFiveStarPmf(
        isWeapon: isWeapon,
        currentPity: resolvedPity,
      );
      final cdf1 = ProbabilityAssumptionProfile.cdfFromPmf(pmf1);

      // Preserve pure mathematical heavy-tail values without artificial clamping
      final int exp = ProbabilityAssumptionProfile.expectedFromPmf(pmf1)
          .round();
      final int safePulls = ProbabilityAssumptionProfile.quantileFromCdf(
        cdf1,
        0.80,
      );
      final int badLuckPulls = ProbabilityAssumptionProfile.quantileFromCdf(
        cdf1,
        0.95,
      );

      return ScenarioPulls(
        expected: exp,
        safe: safePulls,
        badLuck: badLuckPulls,
        worstCase: worst,
        expectedProbability: exp < cdf1.length ? cdf1[exp] : 1.0,
        safeProbability: safePulls < cdf1.length ? cdf1[safePulls] : 0.80,
        badLuckProbability: badLuckPulls < cdf1.length
            ? cdf1[badLuckPulls]
            : 0.95,
        worstCaseProbability: 1.0,
      );
    }

    // ==========================================
    // 2. HARD LOCK & OPTIONAL (Full Guarantee Budgeting)
    // ==========================================
    if (isWeapon) {
      // Weapon banner: Fate Point guarantee requires banner scope, matching banner instance, and matching canonical item identity
      final hasGuarantee = effectiveWeaponState.hasFatePointGuaranteeFor(
        targetCanonicalItemId: target.canonicalItemId,
        targetBannerInstanceId: target.bannerInstanceId,
        targetWeaponName: target.name,
      );

      int worstFirst;
      if (hasGuarantee) {
        // Guaranteed target weapon on next 5★
        worstFirst = effectiveRemainingFirst;
      } else {
        // Worst case: 1 off-target 5★ then guaranteed target 5★
        worstFirst = effectiveRemainingFirst + hardPity;
      }

      final pmfFirst = profile.computeSingleFiveStarPmf(
        isWeapon: true,
        currentPity: resolvedPity,
      );
      final pmfFresh = profile.computeSingleFiveStarPmf(
        isWeapon: true,
        currentPity: 0,
      );

      List<double> weaponCopyPmf;
      if (hasGuarantee) {
        weaponCopyPmf = pmfFirst;
      } else {
        // 37.5% selected on 1st 5★, 62.5% requires 2nd 5★
        final pmfTwoCycles = ProbabilityAssumptionProfile.convolvePmf(
          pmfFirst,
          pmfFresh,
        );
        final maxLen = math.max(pmfFirst.length, pmfTwoCycles.length);
        weaponCopyPmf = List<double>.filled(maxLen, 0.0);
        for (int i = 0; i < maxLen; i++) {
          final p1 = i < pmfFirst.length ? pmfFirst[i] : 0.0;
          final p2 = i < pmfTwoCycles.length ? pmfTwoCycles[i] : 0.0;
          weaponCopyPmf[i] = (0.375 * p1) + (0.625 * p2);
        }
      }

      List<double> fullTargetPmf = weaponCopyPmf;
      int totalWorst = worstFirst;

      if (copiesNeeded > 1) {
        final pmfSubsequentCopy = ProbabilityAssumptionProfile.convolvePmf(
          pmfFresh,
          pmfFresh,
        );
        final maxLenSub = math.max(pmfFresh.length, pmfSubsequentCopy.length);
        final singleSubPmf = List<double>.filled(maxLenSub, 0.0);
        for (int i = 0; i < maxLenSub; i++) {
          final p1 = i < pmfFresh.length ? pmfFresh[i] : 0.0;
          final p2 = i < pmfSubsequentCopy.length ? pmfSubsequentCopy[i] : 0.0;
          singleSubPmf[i] = (0.375 * p1) + (0.625 * p2);
        }

        for (int c = 1; c < copiesNeeded; c++) {
          fullTargetPmf = ProbabilityAssumptionProfile.convolvePmf(
            fullTargetPmf,
            singleSubPmf,
          );
          totalWorst += (2 * hardPity);
        }
      }

      final cdf = ProbabilityAssumptionProfile.cdfFromPmf(fullTargetPmf);
      final int exp = ProbabilityAssumptionProfile.expectedFromPmf(
        fullTargetPmf,
      ).round();
      final int safePulls = ProbabilityAssumptionProfile.quantileFromCdf(
        cdf,
        0.80,
      );
      final int badLuckPulls = ProbabilityAssumptionProfile.quantileFromCdf(
        cdf,
        0.95,
      );

      return ScenarioPulls(
        expected: exp,
        safe: safePulls,
        badLuck: badLuckPulls,
        worstCase: totalWorst,
        expectedProbability: exp < cdf.length ? cdf[exp] : 1.0,
        safeProbability: safePulls < cdf.length ? cdf[safePulls] : 0.80,
        badLuckProbability: badLuckPulls < cdf.length
            ? cdf[badLuckPulls]
            : 0.95,
        worstCaseProbability: 1.0,
      );
    } else {
      // Character banner (Banners 301 / 400)
      final isGuaranteed =
          effectiveCharState.guaranteeState == GuaranteeState.guaranteed;
      int worstFirst;
      if (isGuaranteed) {
        worstFirst = effectiveRemainingFirst;
      } else {
        worstFirst = effectiveRemainingFirst + hardPity;
      }

      final pmfFirst = profile.computeSingleFiveStarPmf(
        isWeapon: false,
        currentPity: resolvedPity,
      );
      final pmfFresh = profile.computeSingleFiveStarPmf(
        isWeapon: false,
        currentPity: 0,
      );

      // State-dependent promo probability (no fabricated universal 55%)
      final double pPromo = profile.promoProbabilityFor(effectiveCharState);

      List<double> charCopyPmf;
      if (isGuaranteed || pPromo >= 1.0) {
        charCopyPmf = pmfFirst;
      } else {
        final pmfTwoCycles = ProbabilityAssumptionProfile.convolvePmf(
          pmfFirst,
          pmfFresh,
        );
        final maxLen = math.max(pmfFirst.length, pmfTwoCycles.length);
        charCopyPmf = List<double>.filled(maxLen, 0.0);
        for (int i = 0; i < maxLen; i++) {
          final p1 = i < pmfFirst.length ? pmfFirst[i] : 0.0;
          final p2 = i < pmfTwoCycles.length ? pmfTwoCycles[i] : 0.0;
          charCopyPmf[i] = (pPromo * p1) + ((1.0 - pPromo) * p2);
        }
      }

      List<double> fullTargetPmf = charCopyPmf;
      int totalWorst = worstFirst;

      if (copiesNeeded > 1) {
        final pmfTwoCyclesFresh = ProbabilityAssumptionProfile.convolvePmf(
          pmfFresh,
          pmfFresh,
        );
        final maxLenFresh = math.max(pmfFresh.length, pmfTwoCyclesFresh.length);
        final subFreshPmf = List<double>.filled(maxLenFresh, 0.0);
        final promoRateSub = profile.officialConsolidatedPromoRate;
        for (int i = 0; i < maxLenFresh; i++) {
          final p1 = i < pmfFresh.length ? pmfFresh[i] : 0.0;
          final p2 = i < pmfTwoCyclesFresh.length ? pmfTwoCyclesFresh[i] : 0.0;
          subFreshPmf[i] = (promoRateSub * p1) + ((1.0 - promoRateSub) * p2);
        }

        for (int c = 1; c < copiesNeeded; c++) {
          fullTargetPmf = ProbabilityAssumptionProfile.convolvePmf(
            fullTargetPmf,
            subFreshPmf,
          );
          totalWorst += (2 * hardPity);
        }
      }

      final cdf = ProbabilityAssumptionProfile.cdfFromPmf(fullTargetPmf);
      final int exp = ProbabilityAssumptionProfile.expectedFromPmf(
        fullTargetPmf,
      ).round();
      final int safePulls = ProbabilityAssumptionProfile.quantileFromCdf(
        cdf,
        0.80,
      );
      final int badLuckPulls = ProbabilityAssumptionProfile.quantileFromCdf(
        cdf,
        0.95,
      );

      return ScenarioPulls(
        expected: exp,
        safe: safePulls,
        badLuck: badLuckPulls,
        worstCase: totalWorst,
        expectedProbability: exp < cdf.length ? cdf[exp] : 1.0,
        safeProbability: safePulls < cdf.length ? cdf[safePulls] : 0.80,
        badLuckProbability: badLuckPulls < cdf.length
            ? cdf[badLuckPulls]
            : 0.95,
        worstCaseProbability: 1.0,
      );
    }
  }

  /// Computes the exact discrete PMF of total pulls required to obtain [target]
  /// starting under the given character and weapon states.
  List<double> computeTargetPmf({
    required PlannerTarget target,
    required CharacterPlannerState characterState,
    required WeaponPlannerState weaponState,
  }) {
    final isWeapon = target.itemType.name == 'weapon';
    final copiesNeeded = target.copiesNeeded;
    if (copiesNeeded <= 0) return const [1.0];

    final int resolvedPity = isWeapon
        ? weaponState.currentPity
        : characterState.currentPity;

    if (target.priority == TargetPriority.oneShot) {
      return profile.computeSingleFiveStarPmf(
        isWeapon: isWeapon,
        currentPity: resolvedPity,
      );
    }

    if (isWeapon) {
      final hasGuarantee = weaponState.hasFatePointGuaranteeFor(
        targetCanonicalItemId: target.canonicalItemId,
        targetBannerInstanceId: target.bannerInstanceId,
        targetWeaponName: target.name,
      );
      final pmfFirst = profile.computeSingleFiveStarPmf(
        isWeapon: true,
        currentPity: resolvedPity,
      );
      final pmfFresh = profile.computeSingleFiveStarPmf(
        isWeapon: true,
        currentPity: 0,
      );

      List<double> weaponCopyPmf;
      if (hasGuarantee) {
        weaponCopyPmf = pmfFirst;
      } else {
        final pmfTwoCycles = ProbabilityAssumptionProfile.convolvePmf(
          pmfFirst,
          pmfFresh,
        );
        final maxLen = math.max(pmfFirst.length, pmfTwoCycles.length);
        weaponCopyPmf = List<double>.filled(maxLen, 0.0);
        for (int i = 0; i < maxLen; i++) {
          final p1 = i < pmfFirst.length ? pmfFirst[i] : 0.0;
          final p2 = i < pmfTwoCycles.length ? pmfTwoCycles[i] : 0.0;
          weaponCopyPmf[i] = (0.375 * p1) + (0.625 * p2);
        }
      }

      List<double> fullTargetPmf = weaponCopyPmf;
      if (copiesNeeded > 1) {
        final pmfSubsequentCopy = ProbabilityAssumptionProfile.convolvePmf(
          pmfFresh,
          pmfFresh,
        );
        final maxLenSub = math.max(pmfFresh.length, pmfSubsequentCopy.length);
        final singleSubPmf = List<double>.filled(maxLenSub, 0.0);
        for (int i = 0; i < maxLenSub; i++) {
          final p1 = i < pmfFresh.length ? pmfFresh[i] : 0.0;
          final p2 = i < pmfSubsequentCopy.length ? pmfSubsequentCopy[i] : 0.0;
          singleSubPmf[i] = (0.375 * p1) + (0.625 * p2);
        }
        for (int c = 1; c < copiesNeeded; c++) {
          fullTargetPmf = ProbabilityAssumptionProfile.convolvePmf(
            fullTargetPmf,
            singleSubPmf,
          );
        }
      }
      return fullTargetPmf;
    } else {
      final isGuaranteed =
          characterState.guaranteeState == GuaranteeState.guaranteed;
      final pmfFirst = profile.computeSingleFiveStarPmf(
        isWeapon: false,
        currentPity: resolvedPity,
      );
      final pmfFresh = profile.computeSingleFiveStarPmf(
        isWeapon: false,
        currentPity: 0,
      );
      final double pPromo = profile.promoProbabilityFor(characterState);

      List<double> charCopyPmf;
      if (isGuaranteed || pPromo >= 1.0) {
        charCopyPmf = pmfFirst;
      } else {
        final pmfTwoCycles = ProbabilityAssumptionProfile.convolvePmf(
          pmfFirst,
          pmfFresh,
        );
        final maxLen = math.max(pmfFirst.length, pmfTwoCycles.length);
        charCopyPmf = List<double>.filled(maxLen, 0.0);
        for (int i = 0; i < maxLen; i++) {
          final p1 = i < pmfFirst.length ? pmfFirst[i] : 0.0;
          final p2 = i < pmfTwoCycles.length ? pmfTwoCycles[i] : 0.0;
          charCopyPmf[i] = (pPromo * p1) + ((1.0 - pPromo) * p2);
        }
      }

      List<double> fullTargetPmf = charCopyPmf;
      if (copiesNeeded > 1) {
        final pmfTwoCyclesFresh = ProbabilityAssumptionProfile.convolvePmf(
          pmfFresh,
          pmfFresh,
        );
        final maxLenFresh = math.max(pmfFresh.length, pmfTwoCyclesFresh.length);
        final subFreshPmf = List<double>.filled(maxLenFresh, 0.0);
        final promoRateSub = profile.officialConsolidatedPromoRate;
        for (int i = 0; i < maxLenFresh; i++) {
          final p1 = i < pmfFresh.length ? pmfFresh[i] : 0.0;
          final p2 = i < pmfTwoCyclesFresh.length ? pmfTwoCyclesFresh[i] : 0.0;
          subFreshPmf[i] = (promoRateSub * p1) + ((1.0 - promoRateSub) * p2);
        }
        for (int c = 1; c < copiesNeeded; c++) {
          fullTargetPmf = ProbabilityAssumptionProfile.convolvePmf(
            fullTargetPmf,
            subFreshPmf,
          );
        }
      }
      return fullTargetPmf;
    }
  }

  /// Evaluates the complete sequential planning roadmap against active resources,
  /// verified pity state, and opt-in future income.
  PlannerSimulationResult evaluatePlan({
    required List<PlannerTarget> targets,
    required ResourceState currentResources,
    required BannerPityInfo characterPity,
    required BannerPityInfo weaponPity,
    required List<IncomeSource> incomeSources,
    WeaponFateState? weaponFateState,
    bool includeStarglitter = false,
    DateTime? now,
  }) {
    final effectiveNow = (now ?? DateTime.now()).toUtc();

    final currentResourceState = ResourcePlannerState(
      primogems: currentResources.primogems,
      intertwinedFates: currentResources.intertwinedFates,
      starglitter: currentResources.starglitter,
      includeStarglitterConversion: includeStarglitter,
    );
    final totalCurrentWishes = currentResourceState.executableWishes;

    // Sort targets by orderIndex
    final sortedTargets = List<PlannerTarget>.from(targets)
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    if (sortedTargets.isEmpty) {
      return PlannerSimulationResult(
        targetResults: const [],
        totalCurrentWishes: totalCurrentWishes,
        totalProjectedIncomeWishes: 0,
        totalAvailableWishes: totalCurrentWishes,
        totalWorstCaseWishesNeeded: 0,
        totalExpectedWishesNeeded: 0,
        queueSafePulls: 0,
        queueSafeProbability: 1.0,
        queueBadLuckPulls: 0,
        queueBadLuckProbability: 1.0,
        areAllTargetsSafe: true,
        overallPlanVerdict: 'No targets in queue',
      );
    }

    // Dates are resolved and persisted by the configuration layer. The engine
    // evaluates that immutable schedule without consulting mutable reference data.
    final resolvedTargets = sortedTargets;
    final applicableFate =
        weaponFateState?.accountId == sortedTargets.first.accountId
        ? weaponFateState
        : null;

    // ==========================================
    // 1. Chronology Causality Validation
    // ==========================================
    final schedule = computeFeasibleChronologySchedule(
      resolvedTargets,
      now: effectiveNow,
    );
    final isChronologyValid = schedule.isValid;
    final chronologyError = schedule.conflictMessage;

    // Convert domain BannerPityInfo into initial state machine state
    RadiancePlannerState initialRadiance;
    switch (characterPity.radianceState) {
      case RadianceState.normal:
      case RadianceState.known:
      case RadianceState.estimated:
        initialRadiance = RadianceKnownSequence(characterPity.radianceCount);
      case RadianceState.inactive:
        initialRadiance = const RadianceNormal();
      case RadianceState.unknown:
        initialRadiance = const RadianceHistoryUnknown();
    }

    CharacterPlannerState rollingCharState = CharacterPlannerState(
      currentPity: characterPity.currentPity,
      guaranteeState: characterPity.guaranteeState,
      radianceState: initialRadiance,
      lossStreak: characterPity.radianceCount,
    );

    WeaponPlannerState rollingWeaponState = WeaponPlannerState(
      currentPity: weaponPity.currentPity,
      fatePoints: applicableFate?.fatePoints ?? 0,
      epitomizedTargetItemId: applicableFate?.selectedWeaponItemId,
      currentWeaponBannerInstanceId: applicableFate?.bannerId,
      isCurrentBannerScope: applicableFate != null,
    );

    // Initial ResourceLedger maintaining exact primogem remainders
    final initialLedger = ResourceLedger(
      primogems: currentResources.primogems,
      intertwinedFates: currentResources.intertwinedFates,
      starglitter: currentResources.starglitter,
      includeStarglitterConversion: includeStarglitter,
      lastSimulationInstant: effectiveNow,
    );

    List<WeightedPlannerBranch> activeBranches = [
      WeightedPlannerBranch(
        probability: 1.0,
        characterState: rollingCharState,
        weaponState: rollingWeaponState,
        ledger: initialLedger,
        pullDistribution: const [1.0],
        pullsSpent: 0,
        targetAcquired: true,
        branchName: 'initial',
      ),
    ];

    int cumulativeWorstCase = 0;
    int cumulativeExpected = 0;
    final List<TargetPlanResult> results = [];

    // ==========================================
    // 2. Multi-Branch Sequential Evaluation
    // ==========================================
    for (int i = 0; i < resolvedTargets.length; i++) {
      final target = resolvedTargets[i];
      final isWeapon = target.itemType.name == 'weapon';
      final executionInstant = schedule.executionTimes.isNotEmpty
          ? schedule.executionTimes[i]
          : target.deadline;

      // Calculate scenarios for this target under rolling state or mixed active branches
      ScenarioPulls pullsNeeded;
      if (activeBranches.length > 1) {
        final List<({double weight, List<double> pmf})> branchPmfs = [];
        int maxWorst = 0;
        for (final branch in activeBranches) {
          final bPmf = computeTargetPmf(
            target: target,
            characterState: branch.characterState,
            weaponState: branch.weaponState,
          );
          branchPmfs.add((weight: branch.probability, pmf: bPmf));
          final bPulls = calculatePullsForTarget(
            target: target,
            characterState: branch.characterState,
            weaponState: branch.weaponState,
          );
          if (bPulls.worstCase > maxWorst) {
            maxWorst = bPulls.worstCase;
          }
        }
        final mixedPmf = ProbabilityAssumptionProfile.mixPmfs(branchPmfs);
        final cdf = ProbabilityAssumptionProfile.cdfFromPmf(mixedPmf);
        final exp = ProbabilityAssumptionProfile.expectedFromPmf(mixedPmf)
            .round();
        final safe = ProbabilityAssumptionProfile.quantileFromCdf(cdf, 0.80);
        final badLuck = ProbabilityAssumptionProfile.quantileFromCdf(cdf, 0.95);
        pullsNeeded = ScenarioPulls(
          expected: exp,
          safe: safe,
          badLuck: badLuck,
          worstCase: maxWorst,
          expectedProbability: exp < cdf.length ? cdf[exp] : 1.0,
          safeProbability: safe < cdf.length ? cdf[safe] : 0.80,
          badLuckProbability: badLuck < cdf.length ? cdf[badLuck] : 0.95,
          worstCaseProbability: 1.0,
        );
      } else {
        pullsNeeded = calculatePullsForTarget(
          target: target,
          characterState: activeBranches.isNotEmpty
              ? activeBranches.first.characterState
              : rollingCharState,
          weaponState: activeBranches.isNotEmpty
              ? activeBranches.first.weaponState
              : rollingWeaponState,
        );
      }

      cumulativeWorstCase += pullsNeeded.worstCase;
      cumulativeExpected += pullsNeeded.expected;

      // Use the same exact currency ledger for summaries and branch simulation.
      final availableAtDeadline = initialLedger
          .accrueIncome(incomeSources, executionInstant)
          .executableWishes;
      final projectedIncomeWishes = availableAtDeadline - totalCurrentWishes;

      // ==========================================
      // 3. Multi-Branch Worst-Case Analysis
      // ==========================================
      int futureHardLocksWorstCase = 0;
      String? firstEndangeredHardLockName;

      for (int j = i + 1; j < resolvedTargets.length; j++) {
        final futureTarget = resolvedTargets[j];
        if (futureTarget.priority == TargetPriority.hardLock) {
          final isFutureWeapon = futureTarget.itemType.name == 'weapon';
          final futureHardPity = isFutureWeapon
              ? profile.weaponHardPity
              : profile.characterHardPity;
          final futureCopies = futureTarget.copiesNeeded;
          if (futureCopies > 0) {
            final worstForFuture = isFutureWeapon
                ? (2 * futureHardPity * futureCopies)
                : ((2 * futureHardPity) +
                      ((futureCopies - 1) * 2 * futureHardPity));
            futureHardLocksWorstCase += worstForFuture;
            firstEndangeredHardLockName ??= futureTarget.name;
          }
        }
      }

      final queueProtectionDemand =
          cumulativeWorstCase + futureHardLocksWorstCase;

      TargetFeasibility feasibility;
      String verdictTitle;
      String verdictDescription;
      int shortfall = 0;
      int shortfallExpected = 0;

      if (!isChronologyValid) {
        feasibility = TargetFeasibility.invalidChronology;
        verdictTitle = 'Cronología inválida';
        verdictDescription =
            chronologyError ?? 'Conflicto en la línea temporal';
      } else if (target.priority == TargetPriority.optional &&
          firstEndangeredHardLockName != null &&
          availableAtDeadline < queueProtectionDemand) {
        feasibility = TargetFeasibility.risk;
        shortfall = queueProtectionDemand - availableAtDeadline;
        verdictTitle = 'Pone en riesgo la reserva';
        verdictDescription =
            'Gastar en este objetivo deja sin presupuesto seguro a $firstEndangeredHardLockName (déficit de $shortfall tiradas para peor caso global).';
      } else if (target.priority == TargetPriority.oneShot) {
        if (firstEndangeredHardLockName != null &&
            availableAtDeadline < queueProtectionDemand) {
          feasibility = TargetFeasibility.risk;
          shortfall = queueProtectionDemand - availableAtDeadline;
          verdictTitle = 'Pone en riesgo la reserva';
          verdictDescription =
              'Si ganas este 50/50, $firstEndangeredHardLockName no tendrá garantía y faltarán $shortfall tiradas para proteger su peor caso.';
        } else if (availableAtDeadline >= cumulativeWorstCase) {
          feasibility = TargetFeasibility.safe;
          verdictTitle = 'Intento 50/50 planificado (1 ciclo)';
          verdictDescription =
              'Coste limitado a ${pullsNeeded.worstCase} tiradas como máximo. Las reservas posteriores quedan protegidas.';
        } else if (availableAtDeadline >= cumulativeExpected) {
          feasibility = TargetFeasibility.risk;
          shortfall = cumulativeWorstCase - availableAtDeadline;
          verdictTitle = 'Riesgo moderado';
          verdictDescription =
              'Cubierto bajo suerte promedio (${pullsNeeded.expected} tiradas), pero un hard pity (hasta ${pullsNeeded.worstCase}) agotaría tu reserva.';
        } else {
          feasibility = TargetFeasibility.insufficient;
          shortfall = cumulativeWorstCase - availableAtDeadline;
          verdictTitle = 'No cabe en worst-case';
          verdictDescription =
              'Faltan $shortfall tiradas para completar un ciclo de pity en la fecha prevista.';
        }
      } else {
        if (totalCurrentWishes >= cumulativeWorstCase) {
          feasibility = TargetFeasibility.safe;
          verdictTitle = 'Inmediatamente cubierto en peor caso';
          verdictDescription =
              'Tus $totalCurrentWishes tiradas actuales ya cubren el peor caso matemático ($cumulativeWorstCase tiradas) sin depender de ingresos futuros.';
        } else if (availableAtDeadline >= cumulativeWorstCase) {
          feasibility = TargetFeasibility.safe;
          verdictTitle = 'Peor caso cubierto con la configuración actual';
          verdictDescription =
              'Cubierto con tus $totalCurrentWishes deseos actuales y $projectedIncomeWishes proyectados de fuentes configuradas.';
        } else if (availableAtDeadline >= cumulativeExpected) {
          feasibility = TargetFeasibility.risk;
          shortfall = cumulativeWorstCase - availableAtDeadline;
          verdictTitle = 'Alcanzable en escenario esperado';
          verdictDescription =
              'Requiere ganar el 50/50 o soft pity (faltan $shortfall tiradas para garantizar el peor caso absoluto).';
        } else {
          feasibility = TargetFeasibility.insufficient;
          shortfall = cumulativeWorstCase - availableAtDeadline;
          shortfallExpected = cumulativeExpected - availableAtDeadline;
          verdictTitle = 'Presupuesto insuficiente';
          verdictDescription =
              'Faltan $shortfall tiradas para el peor caso y $shortfallExpected tiradas para el escenario promedio a la fecha prevista.';
        }
      }

      // ==========================================
      // 4. Branch-Conditioned Tree Propagation
      // ==========================================
      final List<WeightedPlannerBranch> nextBranches = [];
      CharacterPlannerState nextCharWorstCase;
      WeaponPlannerState nextWeaponWorstCase;

      for (final branch in activeBranches) {
        // Accrue income strictly along [branch.ledger.lastSimulationInstant, executionInstant)
        final ledgerWithIncome = branch.ledger.accrueIncome(
          incomeSources,
          executionInstant,
          referenceNow: effectiveNow,
        );

        if (target.priority == TargetPriority.oneShot) {
          if (isWeapon) {
            final hasGuarantee = branch.weaponState.hasFatePointGuaranteeFor(
              targetCanonicalItemId: target.canonicalItemId,
              targetBannerInstanceId: target.bannerInstanceId,
              targetWeaponName: target.name,
            );
            final pWin = hasGuarantee ? 1.0 : 0.375;
            final singlePmf = profile.computeSingleFiveStarPmf(
              isWeapon: true,
              currentPity: branch.weaponState.currentPity,
            );
            final int expCost = ProbabilityAssumptionProfile.expectedFromPmf(
              singlePmf,
            ).round();
            final convolvedDist = ProbabilityAssumptionProfile.convolvePmf(
              branch.pullDistribution,
              singlePmf,
            );

            // Win branch
            nextBranches.add(
              WeightedPlannerBranch(
                probability: branch.probability * pWin,
                characterState: branch.characterState,
                weaponState: branch.weaponState.copyWith(
                  currentPity: 0,
                  fatePoints: 0,
                  clearPath: true,
                ),
                ledger: ledgerWithIncome.spendPulls(expCost),
                pullDistribution: convolvedDist,
                pullsSpent: branch.pullsSpent + expCost,
                targetAcquired: true,
                branchName: branch.branchName == 'initial'
                    ? 'weapon_won'
                    : '${branch.branchName} -> ${target.name}_win',
              ),
            );

            // Loss branch
            if (pWin < 1.0) {
              nextBranches.add(
                WeightedPlannerBranch(
                  probability: branch.probability * (1.0 - pWin),
                  characterState: branch.characterState,
                  weaponState: branch.weaponState.copyWith(
                    currentPity: 0,
                    fatePoints: 1,
                    isCurrentBannerScope: true,
                    epitomizedTargetItemId: target.canonicalItemId,
                    selectedWeaponName: target.name,
                    currentWeaponBannerInstanceId: target.bannerInstanceId,
                  ),
                  ledger: ledgerWithIncome.spendPulls(expCost),
                  pullDistribution: convolvedDist,
                  pullsSpent: branch.pullsSpent + expCost,
                  targetAcquired: false,
                  branchName: branch.branchName == 'initial'
                      ? 'weapon_lost_fate_gained'
                      : '${branch.branchName} -> ${target.name}_loss',
                ),
              );
            }
          } else {
            // Character ONE SHOT
            final pWin = profile.promoProbabilityFor(branch.characterState);
            final singlePmf = profile.computeSingleFiveStarPmf(
              isWeapon: false,
              currentPity: branch.characterState.currentPity,
            );
            final int expCost = ProbabilityAssumptionProfile.expectedFromPmf(
              singlePmf,
            ).round();
            final convolvedDist = ProbabilityAssumptionProfile.convolvePmf(
              branch.pullDistribution,
              singlePmf,
            );

            // Win branch: promo acquired, subsequent character starts 50/50
            nextBranches.add(
              WeightedPlannerBranch(
                probability: branch.probability * pWin,
                characterState: branch.characterState.copyWith(
                  currentPity: 0,
                  guaranteeState: GuaranteeState.notGuaranteed,
                  radianceState: const RadianceNormal(),
                  lossStreak: 0,
                ),
                weaponState: branch.weaponState,
                ledger: ledgerWithIncome.spendPulls(expCost),
                pullDistribution: convolvedDist,
                pullsSpent: branch.pullsSpent + expCost,
                targetAcquired: true,
                branchName: branch.branchName == 'initial'
                    ? 'promo_won'
                    : '${branch.branchName} -> ${target.name}_win',
              ),
            );

            // Loss branch: standard acquired, subsequent character starts guaranteed = true!
            if (pWin < 1.0) {
              final nextStreak = branch.characterState.lossStreak + 1;
              RadiancePlannerState nextRadiance;
              if (branch.characterState.radianceState
                  is RadianceHistoryUnknown) {
                nextRadiance = const RadianceHistoryUnknown();
              } else if (nextStreak >= 2) {
                nextRadiance = const RadianceGuaranteedNextEligible();
              } else {
                nextRadiance = RadianceKnownSequence(nextStreak);
              }

              nextBranches.add(
                WeightedPlannerBranch(
                  probability: branch.probability * (1.0 - pWin),
                  characterState: branch.characterState.copyWith(
                    currentPity: 0,
                    guaranteeState: GuaranteeState.guaranteed,
                    radianceState: nextRadiance,
                    lossStreak: nextStreak,
                  ),
                  weaponState: branch.weaponState,
                  ledger: ledgerWithIncome.spendPulls(expCost),
                  pullDistribution: convolvedDist,
                  pullsSpent: branch.pullsSpent + expCost,
                  targetAcquired: false,
                  branchName: branch.branchName == 'initial'
                      ? 'lost_50_50_guaranteed_next'
                      : '${branch.branchName} -> ${target.name}_loss',
                ),
              );
            }
          }
        } else {
          // HARD LOCK or OPTIONAL
          final targetPmf = computeTargetPmf(
            target: target,
            characterState: branch.characterState,
            weaponState: branch.weaponState,
          );
          final int expCost = ProbabilityAssumptionProfile.expectedFromPmf(
            targetPmf,
          ).round();
          final convolvedDist = ProbabilityAssumptionProfile.convolvePmf(
            branch.pullDistribution,
            targetPmf,
          );

          nextBranches.add(
            WeightedPlannerBranch(
              probability: branch.probability,
              characterState: isWeapon
                  ? branch.characterState
                  : branch.characterState.copyWith(
                      currentPity: 0,
                      guaranteeState: GuaranteeState.notGuaranteed,
                      radianceState: const RadianceNormal(),
                      lossStreak: 0,
                    ),
              weaponState: isWeapon
                  ? branch.weaponState.copyWith(
                      currentPity: 0,
                      fatePoints: 0,
                      clearPath: true,
                    )
                  : branch.weaponState,
              ledger: ledgerWithIncome.spendPulls(expCost),
              pullDistribution: convolvedDist,
              pullsSpent: branch.pullsSpent + expCost,
              targetAcquired: true,
              branchName: branch.branchName == 'initial'
                  ? '${target.name}_acquired'
                  : '${branch.branchName} -> ${target.name}_acquired',
            ),
          );
        }
      }

      activeBranches = nextBranches;

      // Update deterministic worst-case state
      if (isWeapon) {
        nextCharWorstCase = rollingCharState;
        if (target.priority == TargetPriority.oneShot) {
          nextWeaponWorstCase = rollingWeaponState.copyWith(
            currentPity: 0,
            fatePoints: 1,
          );
        } else {
          nextWeaponWorstCase = rollingWeaponState.copyWith(
            currentPity: 0,
            fatePoints: 0,
            clearPath: true,
          );
        }
      } else {
        nextWeaponWorstCase = rollingWeaponState;
        nextCharWorstCase = rollingCharState.copyWith(
          currentPity: 0,
          guaranteeState: GuaranteeState.notGuaranteed,
          radianceState: const RadianceNormal(),
          lossStreak: 0,
        );
      }

      results.add(
        TargetPlanResult(
          target: target,
          pullsNeeded: pullsNeeded,
          cumulativeWishesNeededWorstCase: cumulativeWorstCase,
          cumulativeExpectedPulls: cumulativeExpected,
          projectedAvailableWishes: availableAtDeadline,
          currentExecutableWishes: totalCurrentWishes,
          projectedIncomeWishes: projectedIncomeWishes,
          feasibility: feasibility,
          verdictTitle: verdictTitle,
          verdictDescription: verdictDescription,
          shortfall: shortfall,
          shortfallExpected: shortfallExpected,
          isChronologyValid: isChronologyValid,
          chronologyConflictMessage: chronologyError,
          isExpired: target.deadline.isBefore(effectiveNow),
          stateDistributionAfter: StateDistribution(activeBranches),
          characterStateAfterWorstCase: nextCharWorstCase,
          weaponStateAfterWorstCase: nextWeaponWorstCase,
          probabilityCertainty: isWeapon
              ? (rollingWeaponState.hasFatePointGuaranteeFor(
                      targetCanonicalItemId: target.canonicalItemId,
                      targetBannerInstanceId: target.bannerInstanceId,
                      targetWeaponName: target.name,
                    )
                    ? ProbabilityCertainty.exactGuaranteed
                    : ProbabilityCertainty.stateModelDerived)
              : profile.promoProbabilityCertaintyFor(rollingCharState),
          ledgerAfter: activeBranches.isNotEmpty
              ? activeBranches.first.ledger
              : null,
        ),
      );

      // Advance rolling states
      rollingCharState = nextCharWorstCase;
      rollingWeaponState = nextWeaponWorstCase;
    }

    // ==========================================
    // 5. Joint Queue Quantiles (Mixture of Convolved Branches)
    // ==========================================
    final jointPmf = ProbabilityAssumptionProfile.mixPmfs(
      activeBranches
          .map((b) => (weight: b.probability, pmf: b.pullDistribution))
          .toList(),
    );

    final jointCdf = ProbabilityAssumptionProfile.cdfFromPmf(jointPmf);
    final queueSafePulls = jointCdf.isNotEmpty
        ? ProbabilityAssumptionProfile.quantileFromCdf(jointCdf, 0.80)
        : cumulativeWorstCase;
    final queueSafeProb =
        jointCdf.isNotEmpty && queueSafePulls < jointCdf.length
        ? jointCdf[queueSafePulls]
        : 0.80;

    final queueBadLuckPulls = jointCdf.isNotEmpty
        ? ProbabilityAssumptionProfile.quantileFromCdf(jointCdf, 0.95)
        : cumulativeWorstCase;
    final queueBadLuckProb =
        jointCdf.isNotEmpty && queueBadLuckPulls < jointCdf.length
        ? jointCdf[queueBadLuckPulls]
        : 0.95;

    final totalExpectedWishes = jointPmf.isNotEmpty
        ? ProbabilityAssumptionProfile.expectedFromPmf(jointPmf).round()
        : cumulativeExpected;

    // The queue's budget ends at its last feasible execution instant.
    final horizon = isChronologyValid
        ? schedule.executionTimes.last
        : effectiveNow;
    final totalAvailable = initialLedger
        .accrueIncome(incomeSources, horizon)
        .executableWishes;
    final totalProjectedIncomeWishes = totalAvailable - totalCurrentWishes;

    final areAllSafe =
        results.isNotEmpty &&
        results.every((r) => r.feasibility == TargetFeasibility.safe);

    String overallVerdict;
    if (!isChronologyValid) {
      overallVerdict =
          'Error de cronología: objetivos ordenados fuera de tiempo.';
    } else if (totalCurrentWishes >= cumulativeWorstCase) {
      overallVerdict =
          'Toda la cola está inmediatamente protegida en peor caso.';
    } else if (areAllSafe) {
      overallVerdict =
          'Todos los objetivos están cubiertos bajo la configuración actual.';
    } else if (results.every(
      (r) => r.projectedAvailableWishes >= r.cumulativeExpectedPulls,
    )) {
      overallVerdict =
          'Plan viable en escenario esperado, pero con riesgo en peor caso.';
    } else {
      overallVerdict = 'Déficit presupuestario para la cola completa.';
    }

    return PlannerSimulationResult(
      targetResults: results,
      totalCurrentWishes: totalCurrentWishes,
      totalProjectedIncomeWishes: totalProjectedIncomeWishes,
      totalAvailableWishes: totalAvailable,
      totalWorstCaseWishesNeeded: cumulativeWorstCase,
      totalExpectedWishesNeeded: totalExpectedWishes,
      queueSafePulls: queueSafePulls,
      queueSafeProbability: queueSafeProb,
      queueBadLuckPulls: queueBadLuckPulls,
      queueBadLuckProbability: queueBadLuckProb,
      areAllTargetsSafe: areAllSafe,
      isChronologyValid: isChronologyValid,
      chronologyErrorMessage: chronologyError,
      overallPlanVerdict: overallVerdict,
    );
  }
}
