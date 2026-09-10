import 'package:flutter/material.dart';

import '../../../../domain/models/planner_target.dart';
import '../../../../domain/services/planner_engine.dart';
import '../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../ui/components/app_progress_bar.dart';
import '../../../../ui/components/app_item_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../planner/presentation/planner_localization.dart';

class NextTargetCard extends StatelessWidget {
  final TargetPlanResult? planResult;
  final int availableWishes;
  final VoidCallback onOpenPlanner;

  const NextTargetCard({
    super.key,
    required this.planResult,
    required this.availableWishes,
    required this.onOpenPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (planResult == null) {
      return AppCard(
        isInteractive: true,
        onTap: onOpenPlanner,
        padding: const EdgeInsets.all(AppSpacing.spacing20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flag_outlined,
              size: 28,
              color: context.appColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.spacing8),
            Text(
              l10n.noPlannerTargetSet,
              style: AppTypography.titleSmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.tapToSetGoal,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    final target = planResult!.target;
    final safeBudget = planResult!.pullsNeeded.worstCase;
    final progress = safeBudget > 0
        ? (availableWishes / safeBudget).clamp(0.0, 1.0)
        : 1.0;
    final dateFormat = AppDateTimeFormatter.of(context);

    return AppCard(
      isInteractive: true,
      onTap: onOpenPlanner,
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.nextTargetGoal,
                style: AppTypography.titleSmall.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
              AppBadge(
                label: switch (target.priority) {
                  TargetPriority.hardLock => l10n.priorityHardLock,
                  TargetPriority.optional => l10n.priorityOptional,
                  TargetPriority.oneShot => l10n.priorityOneShot,
                },
                variant: target.priority == TargetPriority.hardLock
                    ? AppBadgeVariant.danger
                    : AppBadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing12),

          // Target Name & Desired State with collectible Card Art
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppItemCard(
                canonicalItemId: target.canonicalItemId,
                itemName: target.name,
                rarity: 5,
                itemType: target.itemType,
                size: AppItemCardSize.medium,
                hasGlow: true,
              ),
              const SizedBox(width: AppSpacing.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${target.name} ${target.desiredState}',
                      style: AppTypography.titleMedium.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      l10n.targetDate(
                        dateFormat.calendarDate(target.estimatedDate),
                      ),
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      localizedCopyTransition(l10n, target),
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.goldAccent,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              _FeasibilityBadge(feasibility: planResult!.feasibility),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing16),

          // Budget breakdown
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                l10n.reservesOutOf(availableWishes, safeBudget),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              Text(
                progress >= 1.0
                    ? l10n.worstCaseCovered
                    : l10n.towardsWorstCase((progress * 100).toInt()),
                style: AppTypography.labelSmall.copyWith(
                  color: progress >= 1.0
                      ? context.appColors.success
                      : context.appColors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing6),
          AppProgressBar(
            value: progress,
            height: 6,
            variant: progress >= 1.0
                ? AppProgressVariant.green
                : AppProgressVariant.gold,
          ),
        ],
      ),
    );
  }
}

class _FeasibilityBadge extends StatelessWidget {
  final TargetFeasibility feasibility;

  const _FeasibilityBadge({required this.feasibility});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    AppBadgeVariant variant;
    IconData icon;
    switch (feasibility) {
      case TargetFeasibility.safe:
        variant = AppBadgeVariant.success;
        icon = Icons.check_circle_outline;
        break;
      case TargetFeasibility.risk:
        variant = AppBadgeVariant.warning;
        icon = Icons.warning_amber;
        break;
      case TargetFeasibility.insufficient:
        variant = AppBadgeVariant.danger;
        icon = Icons.error_outline;
        break;
      case TargetFeasibility.invalidChronology:
        variant = AppBadgeVariant.danger;
        icon = Icons.schedule_send;
        break;
    }

    final label = switch (feasibility) {
      TargetFeasibility.safe => l10n.feasibilitySafe,
      TargetFeasibility.risk => l10n.feasibilityRisk,
      TargetFeasibility.insufficient => l10n.feasibilityInsufficient,
      TargetFeasibility.invalidChronology => l10n.feasibilityInvalidChronology,
    };

    return AppBadge(label: label, variant: variant, icon: Icon(icon, size: 12));
  }
}
