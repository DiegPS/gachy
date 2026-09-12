import 'dart:math' as math;

enum IncomeFrequency {
  daily,
  perPatch,
  oneTime;

  String get displayName {
    switch (this) {
      case IncomeFrequency.daily:
        return 'Daily';
      case IncomeFrequency.perPatch:
        return 'Per 6-week Patch';
      case IncomeFrequency.oneTime:
        return 'One-time Event';
    }
  }
}

enum IncomeConfidence {
  fixedManual,
  recurringUserEnabled,
  estimated;

  String get displayName {
    switch (this) {
      case IncomeConfidence.fixedManual:
        return 'Fixed / Manual';
      case IncomeConfidence.recurringUserEnabled:
        return 'User-enabled Recurring';
      case IncomeConfidence.estimated:
        return 'Estimated';
    }
  }
}

class IncomeSource {
  final String id;
  final String name;
  final int amount; // in primogems
  final IncomeFrequency frequency;
  final DateTime startDate;
  final DateTime endDate;
  final bool isEnabled;
  final String category;
  final IncomeConfidence confidence;

  const IncomeSource({
    required this.id,
    required this.name,
    required this.amount,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    this.isEnabled = false, // Strictly opt-in by default
    this.category = 'General',
    this.confidence = IncomeConfidence.recurringUserEnabled,
  });

  /// Calculate total projected primogems between `now` and a target deadline.
  /// Counts scheduled payments after `now`, up to and including the deadline.
  int calculateProjectedPrimogems(DateTime targetDeadline, {DateTime? now}) {
    if (!isEnabled) return 0;

    final referenceDate = now ?? DateTime.now();
    if (frequency == IncomeFrequency.oneTime) {
      return startDate.isAfter(referenceDate) &&
              !startDate.isAfter(targetDeadline)
          ? amount
          : 0;
    }
    final effectiveEnd = targetDeadline.isBefore(endDate)
        ? targetDeadline
        : endDate;
    if (!effectiveEnd.isAfter(referenceDate) ||
        !effectiveEnd.isAfter(startDate)) {
      return 0;
    }
    final period = frequency == IncomeFrequency.daily
        ? const Duration(days: 1)
        : const Duration(days: 42);
    int paymentsThrough(DateTime instant) => instant.isBefore(startDate)
        ? 0
        : instant.difference(startDate).inMicroseconds ~/ period.inMicroseconds;
    return math.max(
          0,
          paymentsThrough(effectiveEnd) - paymentsThrough(referenceDate),
        ) *
        amount;
  }

  /// Calculate total projected primogems strictly within the sequential interval (from, to].
  /// Telescoping evaluation guarantees that sum of sequential intervals matches overall projection.
  int calculateProjectedPrimogemsBetween(
    DateTime from,
    DateTime to, {
    DateTime? referenceNow,
  }) {
    if (!isEnabled) return 0;
    if (to.isBefore(from) || to.isAtSameMomentAs(from)) return 0;

    final refNow = referenceNow ?? from;
    final totalTo = calculateProjectedPrimogems(to, now: refNow);
    final totalFrom = calculateProjectedPrimogems(from, now: refNow);

    return math.max(0, totalTo - totalFrom);
  }

  IncomeSource copyWith({
    String? id,
    String? name,
    int? amount,
    IncomeFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool? isEnabled,
    String? category,
    IncomeConfidence? confidence,
  }) {
    return IncomeSource(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isEnabled: isEnabled ?? this.isEnabled,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
    );
  }
}
