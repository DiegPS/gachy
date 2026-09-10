import '../../../domain/models/planner_target.dart';
import '../../../domain/services/planner_engine.dart';
import '../../../l10n/generated/app_localizations.dart';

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
  if (!result.isChronologyValid ||
      result.feasibility == TargetFeasibility.invalidChronology) {
    return l10n.plannerInvalidTitle;
  }
  if (result.target.priority == TargetPriority.oneShot &&
      result.feasibility != TargetFeasibility.insufficient) {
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
      result.feasibility != TargetFeasibility.insufficient) {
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
  if (simulation.totalAvailableWishes >= simulation.totalExpectedWishesNeeded) {
    return l10n.plannerQueueExpected;
  }
  return l10n.plannerQueueInsufficient;
}
