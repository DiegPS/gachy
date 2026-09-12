import '../models/income_source.dart';
import '../models/planner_target.dart';
import '../models/wish.dart';

enum PlannerValidationIssue { name, copies, dates, expired, identity, amount }

class PlannerConfiguration {
  const PlannerConfiguration();

  PlannerValidationIssue? validateTarget(PlannerTarget target, DateTime now) {
    if (target.name.trim().isEmpty) return PlannerValidationIssue.name;
    final maxCopies = target.itemType == WishItemType.weapon ? 5 : 7;
    if (target.currentCopies < 0 ||
        target.desiredCopies > maxCopies ||
        target.desiredCopies <= target.currentCopies ||
        (target.priority == TargetPriority.oneShot &&
            target.copiesNeeded != 1)) {
      return PlannerValidationIssue.copies;
    }
    if (target.deadline.isBefore(target.availableFrom)) {
      return PlannerValidationIssue.dates;
    }
    if (target.deadline.isBefore(now)) return PlannerValidationIssue.expired;
    if (target.dateSource == TargetDateSource.officialBanner &&
        (target.canonicalItemId == null || target.bannerInstanceId == null)) {
      return PlannerValidationIssue.identity;
    }
    return null;
  }

  PlannerValidationIssue? validateIncome(IncomeSource source) {
    if (source.name.trim().isEmpty) return PlannerValidationIssue.name;
    if (source.amount <= 0) return PlannerValidationIssue.amount;
    if (source.frequency != IncomeFrequency.oneTime &&
        source.endDate.isBefore(source.startDate)) {
      return PlannerValidationIssue.dates;
    }
    return null;
  }
}

enum IncomeTemplate {
  custom,
  dailyCommissions,
  subscription,
  event;

  int get suggestedAmount => switch (this) {
    dailyCommissions => 60,
    subscription => 90,
    _ => 0,
  };
  IncomeFrequency get frequency =>
      this == event ? IncomeFrequency.oneTime : IncomeFrequency.daily;
  IncomeConfidence get confidence => this == event
      ? IncomeConfidence.estimated
      : IncomeConfidence.recurringUserEnabled;
}
