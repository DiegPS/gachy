import 'package:flutter/material.dart';

import '../../../../domain/models/planner_target.dart';
import '../../../../domain/services/planner_engine.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../planner_localization.dart';

class PlannerTimelineView extends StatelessWidget {
  final PlannerSimulationResult simulation;

  const PlannerTimelineView({super.key, required this.simulation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.timeline,
                    size: 18,
                    color: context.appColors.goldAccent,
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  Text(
                    l10n.resourceBannerRoadmap,
                    style: AppTypography.titleSmall.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                l10n.totalProjectedReserves(simulation.totalAvailableWishes),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.goldAccentLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing20),

          // Horizontal step sequence
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Step 0: Today
                _TimelineNode(
                  title: l10n.today,
                  subtitle: l10n.wishesReadyCount(
                    simulation.totalCurrentWishes,
                  ),
                  color: context.appColors.info,
                  icon: Icons.account_balance_wallet,
                  isFirst: true,
                ),

                for (final result in simulation.targetResults) ...[
                  _TimelineConnector(
                    label: l10n.averagePullsShort(result.pullsNeeded.expected),
                  ),
                  _TimelineNode(
                    title:
                        '${result.target.name} (${localizedCopyTransition(l10n, result.target)})',
                    subtitle: l10n.worstAndVerdict(
                      result.pullsNeeded.worstCase,
                      localizedPlannerVerdictTitle(l10n, result),
                    ),
                    color: result.feasibility == TargetFeasibility.safe
                        ? context.appColors.success
                        : (result.feasibility == TargetFeasibility.risk
                              ? context.appColors.warning
                              : context.appColors.danger),
                    icon: result.target.itemType.name == 'character'
                        ? Icons.person
                        : Icons.shield,
                  ),
                ],

                // Final Step: Projected Reserves
                _TimelineConnector(
                  label: simulation.totalProjectedIncomeWishes > 0
                      ? l10n.incomeWishesShort(
                          simulation.totalProjectedIncomeWishes,
                        )
                      : l10n.noFutureIncome,
                ),
                _TimelineNode(
                  title: l10n.projectedBalance,
                  subtitle:
                      simulation.totalAvailableWishes >=
                          simulation.totalWorstCaseWishesNeeded
                      ? l10n.surplusWorstCase(
                          simulation.totalAvailableWishes -
                              simulation.totalWorstCaseWishesNeeded,
                        )
                      : l10n.deficitWorstCase(
                          simulation.totalAvailableWishes -
                              simulation.totalWorstCaseWishesNeeded,
                        ),
                  color: simulation.areAllTargetsSafe
                      ? context.appColors.goldAccent
                      : context.appColors.warning,
                  icon: Icons.flag,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final bool isFirst;
  final bool isLast;

  const _TimelineNode({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(AppSpacing.spacing12),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadius.border8,
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.labelLarge.copyWith(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing6),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineConnector extends StatelessWidget {
  final String label;

  const _TimelineConnector({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing8),
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: context.appColors.textMuted,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 1.5,
                color: context.appColors.borderHighlight,
              ),
              Icon(
                Icons.arrow_right,
                size: 16,
                color: context.appColors.borderHighlight,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
