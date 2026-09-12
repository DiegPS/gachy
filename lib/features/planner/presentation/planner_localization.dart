import '../../../domain/models/planner_target.dart';
import '../../../domain/services/planner_engine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../domain/services/planner_configuration.dart';

String? localizedPlannerValidation(
  AppLocalizations l10n,
  PlannerValidationIssue? issue,
) => switch (issue) {
  null => null,
  PlannerValidationIssue.name => l10n.plannerValidationName,
  PlannerValidationIssue.copies => l10n.plannerValidationCopies,
  PlannerValidationIssue.dates => l10n.plannerValidationDates,
  PlannerValidationIssue.expired => l10n.plannerValidationExpired,
  PlannerValidationIssue.identity => l10n.plannerValidationIdentity,
  PlannerValidationIssue.amount => l10n.plannerValidationAmount,
};

String localizedCopyTransition(AppLocalizations l10n, PlannerTarget target) {
  final current = target.currentCopies <= 0
      ? l10n.unowned
      : target.currentState;
  return l10n.copyTransition(
    current,
    target.desiredState,
    l10n.copyCountNeeded(target.copiesNeeded),
  );
}

String localizedPlannerVerdictTitle(
  AppLocalizations l10n,
  TargetPlanResult result,
) {
  if (result.isExpired) return l10n.plannerExpired;
  if (!result.isChronologyValid ||
      result.feasibility == TargetFeasibility.invalidChronology) {
    return l10n.plannerInvalidTitle;
  }
  if (result.target.priority == TargetPriority.oneShot &&
      result.feasibility == TargetFeasibility.safe) {
    return l10n.plannerOneShotTitle;
  }
  return switch (result.feasibility) {
    TargetFeasibility.safe => l10n.plannerSafeTitle,
    TargetFeasibility.risk => l10n.plannerRiskTitle,
    TargetFeasibility.insufficient => l10n.plannerInsufficientTitle,
    TargetFeasibility.invalidChronology => l10n.plannerInvalidTitle,
  };
}

String localizedPlannerVerdictDescription(
  AppLocalizations l10n,
  TargetPlanResult result,
) {
  if (!result.isChronologyValid ||
      result.feasibility == TargetFeasibility.invalidChronology) {
    return l10n.plannerInvalidDescription;
  }
  if (result.target.priority == TargetPriority.oneShot &&
      result.feasibility == TargetFeasibility.safe) {
    return l10n.plannerOneShotDescription(result.pullsNeeded.worstCase);
  }
  return switch (result.feasibility) {
    TargetFeasibility.safe => l10n.plannerSafeDescription,
    TargetFeasibility.risk => l10n.plannerRiskDescription(result.shortfall),
    TargetFeasibility.insufficient => l10n.plannerInsufficientDescription(
      result.shortfall,
      result.shortfallExpected,
    ),
    TargetFeasibility.invalidChronology => l10n.plannerInvalidDescription,
  };
}

String localizedOverallPlannerVerdict(
  AppLocalizations l10n,
  PlannerSimulationResult simulation,
) {
  if (!simulation.isChronologyValid) return l10n.plannerInvalidTitle;
  if (simulation.targetResults.isEmpty) return l10n.plannerNoTargets;
  if (simulation.areAllTargetsSafe) return l10n.plannerQueueSafe;
  if (simulation.isExpectedBudgetCovered) {
    return l10n.plannerQueueExpected;
  }
  return l10n.plannerQueueInsufficient;
}
