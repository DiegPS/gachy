import 'dart:math' as math;

import 'income_source.dart';
import 'pity_status.dart';

/// Semantic state model for Capturing Radiance.
/// Replaces arbitrary 0..3 counters with explicit stateful semantics.
sealed class RadiancePlannerState {
  const RadiancePlannerState();
}

/// History does not contain enough chronological context to determine Radiance state
class RadianceHistoryUnknown extends RadiancePlannerState {
  const RadianceHistoryUnknown();

  @override
  String toString() => 'RadianceHistoryUnknown';

  @override
  bool operator ==(Object other) => other is RadianceHistoryUnknown;

  @override
  int get hashCode => 0;
}

/// Normal 50/50 state without specific sequence accumulation
class RadianceNormal extends RadiancePlannerState {
  const RadianceNormal();

  @override
  String toString() => 'RadianceNormal';

  @override
  bool operator ==(Object other) => other is RadianceNormal;

  @override
  int get hashCode => 1;
}

/// Known sequence step within HoYoverse's stateful Radiance mechanics
class RadianceKnownSequence extends RadiancePlannerState {
  final int step;
  const RadianceKnownSequence(this.step);

  @override
  String toString() => 'RadianceKnownSequence($step)';

  @override
  bool operator ==(Object other) =>
      other is RadianceKnownSequence && other.step == step;

  @override
  int get hashCode => step.hashCode;
}

/// Mechanically guaranteed to activate Capturing Radiance on next eligible 50/50
class RadianceGuaranteedNextEligible extends RadiancePlannerState {
  const RadianceGuaranteedNextEligible();

  @override
  String toString() => 'RadianceGuaranteedNextEligible';

  @override
  bool operator ==(Object other) => other is RadianceGuaranteedNextEligible;

  @override
  int get hashCode => 2;
}

/// State of the character event banner system (shared across banners 301 and 400)
class CharacterPlannerState {
  final int currentPity;
  final GuaranteeState guaranteeState;
  final RadiancePlannerState radianceState;
  final int lossStreak;

  const CharacterPlannerState({
    required this.currentPity,
    required this.guaranteeState,
    this.radianceState = const RadianceNormal(),
    this.lossStreak = 0,
  });

  CharacterPlannerState copyWith({
    int? currentPity,
    GuaranteeState? guaranteeState,
    RadiancePlannerState? radianceState,
    int? lossStreak,
  }) {
    return CharacterPlannerState(
      currentPity: currentPity ?? this.currentPity,
      guaranteeState: guaranteeState ?? this.guaranteeState,
      radianceState: radianceState ?? this.radianceState,
      lossStreak: lossStreak ?? this.lossStreak,
    );
  }
}

/// State of the weapon event banner system (banner 302)
/// Under Genshin 5.0+ rules, Epitomized Path requires at most 1 Fate Point.
class WeaponPlannerState {
  final int currentPity;
  final int fatePoints; // 0 or 1 under 5.0+ rules
  final bool isCurrentBannerScope;
  final String?
  epitomizedTargetItemId; // Canonical ID of epitomized weapon target
  final String? selectedWeaponName; // Presentation / display only
  final String? currentWeaponBannerInstanceId;

  const WeaponPlannerState({
    required this.currentPity,
    this.fatePoints = 0,
    this.isCurrentBannerScope = true,
    this.epitomizedTargetItemId,
    this.selectedWeaponName,
    this.currentWeaponBannerInstanceId,
  });

  /// Evaluates whether the Fate Point guarantee applies to [targetCanonicalItemId]
  /// on [targetBannerInstanceId].
  ///
  /// Strict Condition per Phase 4.0.2:
  ///   fatePoints == 1 AND
  ///   currentWeaponBannerInstanceId == targetBannerInstanceId AND
  ///   epitomizedTargetItemId == targetCanonicalItemId
  ///
  /// Display names are presentation only and NEVER grant guarantees.
  /// If canonical ID or banner instance ID is missing or mismatched, returns false.
  bool hasFatePointGuaranteeFor({
    required String? targetCanonicalItemId,
    required String? targetBannerInstanceId,
    String? targetWeaponName,
  }) {
    if (fatePoints < 1) return false;
    if (!isCurrentBannerScope) return false;

    // Strict identity check: canonical item ID must match epitomizedTargetItemId
    if (epitomizedTargetItemId == null ||
        targetCanonicalItemId == null ||
        epitomizedTargetItemId!.isEmpty ||
        targetCanonicalItemId.isEmpty ||
        epitomizedTargetItemId != targetCanonicalItemId) {
      return false;
    }

    // Strict banner instance check: must belong to the active banner instance
    if (currentWeaponBannerInstanceId == null ||
        targetBannerInstanceId == null ||
        currentWeaponBannerInstanceId!.isEmpty ||
        targetBannerInstanceId.isEmpty ||
        currentWeaponBannerInstanceId != targetBannerInstanceId) {
      return false;
    }

    return true;
  }

  WeaponPlannerState copyWith({
    bool clearPath = false,
    int? currentPity,
    int? fatePoints,
    bool? isCurrentBannerScope,
    String? epitomizedTargetItemId,
    String? selectedWeaponName,
    String? currentWeaponBannerInstanceId,
  }) {
    return WeaponPlannerState(
      currentPity: currentPity ?? this.currentPity,
      fatePoints: fatePoints ?? this.fatePoints,
      isCurrentBannerScope: isCurrentBannerScope ?? this.isCurrentBannerScope,
      epitomizedTargetItemId: clearPath
          ? null
          : epitomizedTargetItemId ?? this.epitomizedTargetItemId,
      selectedWeaponName: clearPath
          ? null
          : selectedWeaponName ?? this.selectedWeaponName,
      currentWeaponBannerInstanceId: clearPath
          ? null
          : currentWeaponBannerInstanceId ?? this.currentWeaponBannerInstanceId,
    );
  }
}

/// Executable resources available for event banners
class ResourcePlannerState {
  final int primogems;
  final int intertwinedFates;
  final int starglitter;
  final bool includeStarglitterConversion;

  const ResourcePlannerState({
    this.primogems = 0,
    this.intertwinedFates = 0,
    this.starglitter = 0,
    this.includeStarglitterConversion = false,
  });

  /// Total wishes immediately executable on event banners
  int get executableWishes {
    final fromPrimos = primogems ~/ 160;
    final fromStarglitter = includeStarglitterConversion
        ? (starglitter ~/ 5)
        : 0;
    return fromPrimos + intertwinedFates + fromStarglitter;
  }

  ResourceLedger toLedger({required DateTime now}) {
    return ResourceLedger(
      primogems: primogems,
      intertwinedFates: intertwinedFates,
      starglitter: starglitter,
      includeStarglitterConversion: includeStarglitterConversion,
      lastSimulationInstant: now,
    );
  }

  ResourcePlannerState copyWith({
    int? primogems,
    int? intertwinedFates,
    int? starglitter,
    bool? includeStarglitterConversion,
  }) {
    return ResourcePlannerState(
      primogems: primogems ?? this.primogems,
      intertwinedFates: intertwinedFates ?? this.intertwinedFates,
      starglitter: starglitter ?? this.starglitter,
      includeStarglitterConversion:
          includeStarglitterConversion ?? this.includeStarglitterConversion,
    );
  }
}

/// Exact currency ledger tracking primogems, fates, and starglitter without remainder truncation.
/// Prevents artificial loss of remainder primogems across sequential planning intervals.
class ResourceLedger {
  final int primogems;
  final int intertwinedFates;
  final int starglitter;
  final bool includeStarglitterConversion;
  final DateTime lastSimulationInstant;
  final int cumulativeIncomeAccrued; // in primogems
  final int cumulativePullsSpent;

  const ResourceLedger({
    required this.primogems,
    required this.intertwinedFates,
    required this.starglitter,
    this.includeStarglitterConversion = false,
    required this.lastSimulationInstant,
    this.cumulativeIncomeAccrued = 0,
    this.cumulativePullsSpent = 0,
  });

  /// Total wishes executable on event banners at the current instant
  int get executableWishes {
    final fromPrimos = primogems ~/ 160;
    final fromStarglitter = includeStarglitterConversion
        ? (starglitter ~/ 5)
        : 0;
    return fromPrimos + intertwinedFates + fromStarglitter;
  }

  /// Exact remainder primogems (0..159) strictly preserved for future intervals
  int get primogemRemainder => primogems % 160;

  /// Accrue income sequentially across interval (lastSimulationInstant, targetInstant].
  ResourceLedger accrueIncome(
    List<IncomeSource> sources,
    DateTime targetInstant, {
    DateTime? referenceNow,
  }) {
    if (targetInstant.isBefore(lastSimulationInstant)) {
      return this;
    }
    int accruedPrimos = 0;
    for (final source in sources) {
      accruedPrimos += source.calculateProjectedPrimogemsBetween(
        lastSimulationInstant,
        targetInstant,
        referenceNow: referenceNow ?? lastSimulationInstant,
      );
    }

    return ResourceLedger(
      primogems: primogems + accruedPrimos,
      intertwinedFates: intertwinedFates,
      starglitter: starglitter,
      includeStarglitterConversion: includeStarglitterConversion,
      lastSimulationInstant: targetInstant,
      cumulativeIncomeAccrued: cumulativeIncomeAccrued + accruedPrimos,
      cumulativePullsSpent: cumulativePullsSpent,
    );
  }

  /// Deduct pulls spent, prioritising fates first, then primogems, then starglitter
  ResourceLedger spendPulls(int pullsToSpend) {
    if (pullsToSpend <= 0) return this;

    int needed = pullsToSpend;
    int fates = intertwinedFates;
    int primos = primogems;
    int glitter = starglitter;

    // 1. Consume Intertwined Fates first
    if (fates > 0) {
      final spendFates = math.min(fates, needed);
      fates -= spendFates;
      needed -= spendFates;
    }

    // 2. Consume Primogems (160 per pull)
    if (needed > 0 && primos >= 160) {
      final wishesInPrimos = primos ~/ 160;
      final spendPrimos = math.min(wishesInPrimos, needed);
      primos -= (spendPrimos * 160);
      needed -= spendPrimos;
    }

    // 3. Consume Starglitter if enabled (5 per pull)
    if (needed > 0 && includeStarglitterConversion && glitter >= 5) {
      final wishesInGlitter = glitter ~/ 5;
      final spendGlitter = math.min(wishesInGlitter, needed);
      glitter -= (spendGlitter * 5);
      needed -= spendGlitter;
    }

    final pullsActuallyDeducted = pullsToSpend - needed;

    return ResourceLedger(
      primogems: primos,
      intertwinedFates: fates,
      starglitter: glitter,
      includeStarglitterConversion: includeStarglitterConversion,
      lastSimulationInstant: lastSimulationInstant,
      cumulativeIncomeAccrued: cumulativeIncomeAccrued,
      cumulativePullsSpent: cumulativePullsSpent + pullsActuallyDeducted,
    );
  }

  ResourceLedger copyWith({
    int? primogems,
    int? intertwinedFates,
    int? starglitter,
    bool? includeStarglitterConversion,
    DateTime? lastSimulationInstant,
    int? cumulativeIncomeAccrued,
    int? cumulativePullsSpent,
  }) {
    return ResourceLedger(
      primogems: primogems ?? this.primogems,
      intertwinedFates: intertwinedFates ?? this.intertwinedFates,
      starglitter: starglitter ?? this.starglitter,
      includeStarglitterConversion:
          includeStarglitterConversion ?? this.includeStarglitterConversion,
      lastSimulationInstant:
          lastSimulationInstant ?? this.lastSimulationInstant,
      cumulativeIncomeAccrued:
          cumulativeIncomeAccrued ?? this.cumulativeIncomeAccrued,
      cumulativePullsSpent: cumulativePullsSpent ?? this.cumulativePullsSpent,
    );
  }
}

/// Represents an active branch in a multi-state sequential simulation tree
class WeightedPlannerBranch {
  final double probability;
  final CharacterPlannerState characterState;
  final WeaponPlannerState weaponState;
  final ResourceLedger ledger;
  final List<double> pullDistribution;
  final int pullsSpent;
  final bool targetAcquired;
  final String branchName;

  const WeightedPlannerBranch({
    required this.probability,
    required this.characterState,
    required this.weaponState,
    required this.ledger,
    this.pullDistribution = const [1.0],
    required this.pullsSpent,
    required this.targetAcquired,
    required this.branchName,
  });
}

/// A probability distribution over future planner states
class StateDistribution {
  final List<WeightedPlannerBranch> branches;

  const StateDistribution(this.branches);

  bool get isEmpty => branches.isEmpty;
  int get length => branches.length;
}
