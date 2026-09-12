import 'package:flutter/material.dart';

import '../../../../domain/services/planner_engine.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../planner_localization.dart';
import '../../../../domain/models/planner_target.dart';

class ScenarioMatrixCard extends StatelessWidget {
  final TargetPlanResult planResult;

  const ScenarioMatrixCard({super.key, required this.planResult});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pulls = planResult.pullsNeeded;
    final oneShot = planResult.target.priority == TargetPriority.oneShot;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  oneShot
                      ? '${planResult.target.name} · ${l10n.oneShotCycleTitle}'
                      : l10n.pullScenariosFor(
                          planResult.target.name,
                          localizedCopyTransition(l10n, planResult.target),
                        ),
                  style: AppTypography.titleSmall.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              Text(
                l10n.cumulativeBudget(
                  planResult.cumulativeWishesNeededWorstCase,
                ),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.goldAccentLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Row(
            children: [
              Expanded(
                child: _ScenarioPill(
                  title: l10n.expectedAverage,
                  pulls: pulls.expected,
                  color: context.appColors.info,
                  subtitle: l10n.modeledAverage,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: _ScenarioPill(
                  title: l10n.safeProbability(pulls.safeProbabilityPercentage),
                  pulls: pulls.safe,
                  color: context.appColors.success,
                  subtitle: oneShot
                      ? l10n.cycleConfidence
                      : l10n.highConfidenceMargin,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: _ScenarioPill(
                  title: l10n.badLuckProbability(
                    pulls.badLuckProbabilityPercentage,
                  ),
                  pulls: pulls.badLuck,
                  color: context.appColors.warning,
                  subtitle: oneShot ? l10n.cycleTail : l10n.adverseFiftyFifty,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: _ScenarioPill(
                  title: l10n.worstCase,
                  pulls: pulls.worstCase,
                  color: context.appColors.danger,
                  subtitle: oneShot
                      ? l10n.oneShotCycleLimit
                      : l10n.mechanicalGuaranteeCeiling,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing12),
          if (oneShot)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${l10n.oneShotCycleExplanation}\n${l10n.oneShotItemChance((planResult.attemptSuccessProbability * 100).toStringAsFixed(1))}',
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing12,
              vertical: AppSpacing.spacing8,
            ),
            decoration: BoxDecoration(
              color: context.appColors.surfaceCard,
              borderRadius: AppRadius.border8,
              border: Border.all(
                color: context.appColors.borderSubtle.withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: context.appColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                Expanded(
                  child: Text(
                    '${localizedPlannerVerdictTitle(l10n, planResult)}: ${localizedPlannerVerdictDescription(l10n, planResult)}',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenarioPill extends StatelessWidget {
  final String title;
  final int pulls;
  final Color color;
  final String subtitle;

  const _ScenarioPill({
    required this.title,
    required this.pulls,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing12,
        vertical: AppSpacing.spacing10,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: AppRadius.border8,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            AppLocalizations.of(context).pullCount(pulls),
            style: AppTypography.titleMedium.copyWith(
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            subtitle,
            style: AppTypography.labelSmall.copyWith(
              color: context.appColors.textMuted,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
