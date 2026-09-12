import 'dart:math' as math;

import 'wish.dart';

enum TargetPriority {
  hardLock,
  optional,
  oneShot;

  String get displayName {
    switch (this) {
      case TargetPriority.hardLock:
        return 'HARD LOCK';
      case TargetPriority.optional:
        return 'OPTIONAL';
      case TargetPriority.oneShot:
        return 'ONE SHOT';
    }
  }

  String get description {
    switch (this) {
      case TargetPriority.hardLock:
        return 'Must be guaranteed before spending on subsequent targets';
      case TargetPriority.optional:
        return 'Only pull if remaining reserves stay safe for subsequent hard locks';
      case TargetPriority.oneShot:
        return 'Make a single limited 50/50 attempt (1 pity cycle)';
    }
  }
}

enum TargetDateSource {
  officialBanner,
  estimated,
  manual;

  String get displayName {
    switch (this) {
      case TargetDateSource.officialBanner:
        return 'Official Banner';
      case TargetDateSource.estimated:
        return 'Estimated';
      case TargetDateSource.manual:
        return 'Manual';
    }
  }
}

enum TargetFeasibility {
  safe,
  risk,
  insufficient,
  invalidChronology;

  String get displayName {
    switch (this) {
      case TargetFeasibility.safe:
        return 'Safe';
      case TargetFeasibility.risk:
        return 'Risk';
      case TargetFeasibility.insufficient:
        return 'Insufficient';
      case TargetFeasibility.invalidChronology:
        return 'Invalid Chronology';
    }
  }
}

class PlannerTarget {
  final String id;
  final String accountId;
  final String name;
  final WishItemType itemType;
  final String? canonicalItemId;
  final String? bannerInstanceId;

  /// Canonical ownership copy counts:
  /// Characters: 0 = unowned, 1 = C0, 2 = C1, 3 = C2, ..., 7 = C6
  /// Weapons: 0 = unowned, 1 = R1, 2 = R2, ..., 5 = R5
  final int currentCopies;
  final int desiredCopies;

  final TargetPriority priority;
  final DateTime availableFrom;
  final DateTime deadline;
  final TargetDateSource dateSource;
  final int orderIndex;
  final int requiredWorstCasePulls;
  final int requiredExpectedPulls;
  final int pullsAllocated;
  final TargetFeasibility feasibility;
  final String note;
  final bool needsReview;

  PlannerTarget({
    required this.id,
    required this.accountId,
    required this.name,
    required this.itemType,
    this.canonicalItemId,
    this.bannerInstanceId,
    this.currentCopies = 0,
    int? desiredCopies,
    String? desiredState,
    required this.priority,
    DateTime? availableFrom,
    DateTime? deadline,
    DateTime? estimatedDate,
    this.dateSource = TargetDateSource.estimated,
    this.orderIndex = 0,
    this.requiredWorstCasePulls = 0,
    this.requiredExpectedPulls = 0,
    this.pullsAllocated = 0,
    this.feasibility = TargetFeasibility.safe,
    this.note = '',
    this.needsReview = false,
  }) : desiredCopies =
           desiredCopies ??
           (desiredState != null
               ? parseDesiredCopies(desiredState, itemType)
               : 1),
       availableFrom =
           availableFrom ??
           (estimatedDate != null
               ? estimatedDate.subtract(const Duration(days: 21))
               : (deadline != null
                     ? deadline.subtract(const Duration(days: 21))
                     : DateTime(2026, 9, 6))),
       deadline = deadline ?? estimatedDate ?? DateTime(2026, 9, 27);

  /// Mathematical copies needed to reach desired state from current state
  int get copiesNeeded {
    final maxCopies = itemType == WishItemType.character ? 7 : 5;
    final sanitizedCurrent = currentCopies.clamp(0, maxCopies);
    final sanitizedDesired = desiredCopies.clamp(1, maxCopies);
    return math.max(0, sanitizedDesired - sanitizedCurrent);
  }

  /// Backward-compatible alias for estimatedDate (maps to deadline)
  DateTime get estimatedDate => deadline;

  /// Human-readable desired state visual label (e.g. C0, C1, R1, R2)
  String get desiredState {
    if (itemType == WishItemType.character) {
      if (desiredCopies <= 1) return 'C0';
      return 'C${desiredCopies - 1}';
    } else {
      return 'R${desiredCopies.clamp(1, 5)}';
    }
  }

  /// Human-readable current state visual label (e.g. Unowned, C0, R1)
  String get currentState {
    if (currentCopies <= 0) return 'Unowned';
    if (itemType == WishItemType.character) {
      if (currentCopies == 1) return 'C0';
      return 'C${currentCopies - 1}';
    } else {
      return 'R${currentCopies.clamp(1, 5)}';
    }
  }

  /// Expresses the exact copy progression truthfully (e.g. "Unowned → C0 (1 copy)", "C1 → C2 (1 copy)")
  String get copyTransitionLabel =>
      '$currentState → $desiredState ($copiesNeeded ${copiesNeeded == 1 ? "copy" : "copies"})';

  /// Helper factory to convert legacy visual labels (e.g. "C0", "C1", "R1") into canonical copy counts
  factory PlannerTarget.fromLegacy({
    required String id,
    required String accountId,
    required String name,
    required WishItemType itemType,
    required String desiredState,
    required TargetPriority priority,
    required DateTime estimatedDate,
    DateTime? availableFrom,
    int currentCopies = 0,
    int? desiredCopies,
    TargetDateSource dateSource = TargetDateSource.estimated,
    int orderIndex = 0,
    int requiredWorstCasePulls = 0,
    int requiredExpectedPulls = 0,
    int pullsAllocated = 0,
    TargetFeasibility feasibility = TargetFeasibility.safe,
    String note = '',
  }) {
    int resolvedDesired =
        desiredCopies ?? parseDesiredCopies(desiredState, itemType);
    final deadline = estimatedDate;
    final start =
        availableFrom ?? estimatedDate.subtract(const Duration(days: 21));

    return PlannerTarget(
      id: id,
      accountId: accountId,
      name: name,
      itemType: itemType,
      currentCopies: currentCopies,
      desiredCopies: resolvedDesired,
      priority: priority,
      availableFrom: start,
      deadline: deadline,
      dateSource: dateSource,
      orderIndex: orderIndex,
      requiredWorstCasePulls: requiredWorstCasePulls,
      requiredExpectedPulls: requiredExpectedPulls,
      pullsAllocated: pullsAllocated,
      feasibility: feasibility,
      note: note,
    );
  }

  static int parseDesiredCopies(String label, WishItemType type) {
    final clean = label.toUpperCase().trim();
    if (type == WishItemType.character) {
      if (clean.startsWith('C')) {
        final c = int.tryParse(clean.substring(1)) ?? 0;
        return (c + 1).clamp(1, 7);
      }
      return 1;
    } else {
      if (clean.startsWith('R')) {
        final r = int.tryParse(clean.substring(1)) ?? 1;
        return r.clamp(1, 5);
      }
      return 1;
    }
  }

  PlannerTarget copyWith({
    bool clearIdentity = false,
    String? id,
    String? accountId,
    String? name,
    WishItemType? itemType,
    String? canonicalItemId,
    String? bannerInstanceId,
    int? currentCopies,
    int? desiredCopies,
    TargetPriority? priority,
    DateTime? availableFrom,
    DateTime? deadline,
    TargetDateSource? dateSource,
    int? orderIndex,
    int? requiredWorstCasePulls,
    int? requiredExpectedPulls,
    int? pullsAllocated,
    TargetFeasibility? feasibility,
    String? note,
    bool? needsReview,
    // Legacy parameter support
    String? desiredState,
    DateTime? estimatedDate,
  }) {
    int? newDesiredCopies = desiredCopies;
    if (newDesiredCopies == null && desiredState != null) {
      newDesiredCopies = parseDesiredCopies(
        desiredState,
        itemType ?? this.itemType,
      );
    }

    return PlannerTarget(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      name: name ?? this.name,
      itemType: itemType ?? this.itemType,
      canonicalItemId: clearIdentity
          ? null
          : canonicalItemId ?? this.canonicalItemId,
      bannerInstanceId: clearIdentity
          ? null
          : bannerInstanceId ?? this.bannerInstanceId,
      currentCopies: currentCopies ?? this.currentCopies,
      desiredCopies: newDesiredCopies ?? this.desiredCopies,
      priority: priority ?? this.priority,
      availableFrom: availableFrom ?? this.availableFrom,
      deadline: deadline ?? estimatedDate ?? this.deadline,
      dateSource: dateSource ?? this.dateSource,
      orderIndex: orderIndex ?? this.orderIndex,
      requiredWorstCasePulls:
          requiredWorstCasePulls ?? this.requiredWorstCasePulls,
      requiredExpectedPulls:
          requiredExpectedPulls ?? this.requiredExpectedPulls,
      pullsAllocated: pullsAllocated ?? this.pullsAllocated,
      feasibility: feasibility ?? this.feasibility,
      note: note ?? this.note,
      needsReview: needsReview ?? this.needsReview,
    );
  }
}
