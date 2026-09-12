import 'package:flutter/material.dart';

import '../../../../domain/models/planner_target.dart';
import '../../../../domain/services/planner_engine.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../ui/components/app_icon_button.dart';
import '../../../../ui/components/app_item_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../planner_localization.dart';
import '../../../../core/formatting/app_date_time_formatter.dart';

class TargetListView extends StatelessWidget {
  final List<TargetPlanResult> targetPlans;
  final ValueChanged<String> onDeleteTarget;
  final ValueChanged<PlannerTarget>? onEditTarget;
  final void Function(int oldIndex, int newIndex)? onReorderTarget;

  const TargetListView({
    super.key,
    required this.targetPlans,
    required this.onDeleteTarget,
    this.onEditTarget,
    this.onReorderTarget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < targetPlans.length; i++) ...[
          _TargetPlanCard(
            planResult: targetPlans[i],
            stepNumber: i + 1,
            isFirst: i == 0,
            isLast: i == targetPlans.length - 1,
            onDelete: () => onDeleteTarget(targetPlans[i].target.id),
            onEdit: onEditTarget == null
                ? null
                : () => onEditTarget!(targetPlans[i].target),
            onMoveUp: i > 0 && onReorderTarget != null
                ? () => onReorderTarget!(i, i - 1)
                : null,
            onMoveDown: i < targetPlans.length - 1 && onReorderTarget != null
                ? () => onReorderTarget!(i, i + 1)
                : null,
          ),
          const SizedBox(height: AppSpacing.spacing12),
        ],
      ],
    );
  }
}

class _TargetPlanCard extends StatelessWidget {
  final TargetPlanResult planResult;
  final int stepNumber;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  const _TargetPlanCard({
    required this.planResult,
    required this.stepNumber,
    required this.isFirst,
    required this.isLast,
    required this.onDelete,
    this.onEdit,
    this.onMoveUp,
    this.onMoveDown,
  });

  @override
  Widget build(BuildContext context) {
    final target = planResult.target;
    final l10n = AppLocalizations.of(context);
    final priorityLabel = switch (target.priority) {
      TargetPriority.hardLock => l10n.priorityHardLock,
      TargetPriority.optional => l10n.priorityOptional,
      TargetPriority.oneShot => l10n.priorityOneShot,
    };
    final feasibilityLabel = switch (planResult.feasibility) {
      TargetFeasibility.safe => l10n.feasibilitySafe,
      TargetFeasibility.risk => l10n.feasibilityRisk,
      TargetFeasibility.insufficient => l10n.feasibilityInsufficient,
      TargetFeasibility.invalidChronology => l10n.feasibilityInvalidChronology,
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Row(
        children: [
          // Step number bubble
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: context.appColors.surfaceActive,
              borderRadius: AppRadius.borderFull,
            ),
            alignment: Alignment.center,
            child: Text(
              '$stepNumber',
              style: AppTypography.labelMedium.copyWith(
                color: context.appColors.goldAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.spacing12),

          // Collectible Target Card
          AppItemCard(
            canonicalItemId: target.canonicalItemId,
            itemName: target.name,
            rarity: 5,
            itemType: target.itemType,
            size: AppItemCardSize.small,
          ),
          const SizedBox(width: AppSpacing.spacing16),

          // Target Name & Desired State
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${target.name} (${localizedCopyTransition(l10n, target)})',
                        style: AppTypography.titleMedium.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    AppBadge(
                      label: priorityLabel,
                      variant: target.priority == TargetPriority.hardLock
                          ? AppBadgeVariant.danger
                          : AppBadgeVariant.warning,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.spacing2),
                Text(
                  '${target.dateSource == TargetDateSource.officialBanner ? l10n.plannerOfficialDates : l10n.plannerManualDates} · ${AppDateTimeFormatter.of(context).localDateTime(target.availableFrom)} → ${AppDateTimeFormatter.of(context).localDateTime(target.deadline)}',
                  style: AppTypography.bodySmall,
                ),
                Text(
                  target.note.isNotEmpty
                      ? '${target.note} • ${localizedPlannerVerdictTitle(l10n, planResult)}'
                      : localizedPlannerVerdictTitle(l10n, planResult),
                  style: AppTypography.bodySmall.copyWith(
                    color: planResult.feasibility == TargetFeasibility.safe
                        ? context.appColors.textSecondary
                        : (planResult.feasibility == TargetFeasibility.risk
                              ? context.appColors.warning
                              : context.appColors.danger),
                  ),
                ),
              ],
            ),
          ),

          // Required Pulls Summary
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n.worstPulls(planResult.pullsNeeded.worstCase),
                style: AppTypography.labelLarge.copyWith(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing2),
              Text(
                l10n.expectedPulls(planResult.pullsNeeded.expected),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.spacing16),

          // Feasibility Badge
          AppBadge(
            label: feasibilityLabel,
            variant: planResult.feasibility == TargetFeasibility.safe
                ? AppBadgeVariant.success
                : (planResult.feasibility == TargetFeasibility.risk
                      ? AppBadgeVariant.warning
                      : AppBadgeVariant.danger),
            icon: planResult.feasibility == TargetFeasibility.invalidChronology
                ? const Icon(Icons.schedule_send, size: 12)
                : null,
          ),
          const SizedBox(width: AppSpacing.spacing8),

          // Reorder Buttons
          if (onMoveUp != null || onMoveDown != null) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIconButton(
                  icon: const Icon(Icons.keyboard_arrow_up, size: 14),
                  size: 20,
                  onPressed: onMoveUp,
                  tooltip: l10n.moveUp,
                ),
                AppIconButton(
                  icon: const Icon(Icons.keyboard_arrow_down, size: 14),
                  size: 20,
                  onPressed: onMoveDown,
                  tooltip: l10n.moveDown,
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.spacing4),
          ],

          // Delete Action
          AppIconButton(
            icon: const Icon(Icons.edit_outlined),
            size: 28,
            onPressed: onEdit,
            tooltip: l10n.editTarget,
          ),
          AppIconButton(
            icon: const Icon(Icons.delete_outline),
            size: 28,
            onPressed: onDelete,
            tooltip: l10n.removeTarget,
          ),
        ],
      ),
    );
  }
}
