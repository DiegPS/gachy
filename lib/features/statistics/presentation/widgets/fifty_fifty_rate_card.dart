import 'package:flutter/material.dart';

import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../l10n/generated/app_localizations.dart';

class FiftyFiftyRateCard extends StatelessWidget {
  final int wins;
  final int losses;
  final double winRate;

  const FiftyFiftyRateCard({
    super.key,
    required this.wins,
    required this.losses,
    required this.winRate,
  });

  @override
  Widget build(BuildContext context) {
    final total = wins + losses;
    final l10n = AppLocalizations.of(context);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.fiftyFiftyOutcomeRate,
                  style: AppTypography.titleSmall.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppBadge(
                label: l10n.wonAndLost(wins, losses),
                variant: total > 0
                    ? AppBadgeVariant.gold
                    : AppBadgeVariant.neutral,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),

          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                total > 0 ? '${winRate.toStringAsFixed(1)}%' : '—%',
                style: AppTypography.numberHero.copyWith(
                  color: total > 0
                      ? (winRate >= 50.0
                            ? context.appColors.success
                            : context.appColors.warning)
                      : context.appColors.textMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Text(
                  total > 0
                      ? l10n.fiftyFiftyWinRateLabel
                      : l10n.noFiftyFiftyOutcomes,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing16),

          // Horizontal segmented ratio bar
          ClipRRect(
            borderRadius: AppRadius.borderFull,
            child: SizedBox(
              height: 10,
              child: total == 0
                  ? Container(color: context.appColors.borderSubtle)
                  : (losses == 0
                        ? Container(color: context.appColors.success)
                        : (wins == 0
                              ? Container(color: context.appColors.danger)
                              : Row(
                                  children: [
                                    Expanded(
                                      flex: wins,
                                      child: Container(
                                        color: context.appColors.success,
                                      ),
                                    ),
                                    Expanded(
                                      flex: losses,
                                      child: Container(
                                        color: context.appColors.danger,
                                      ),
                                    ),
                                  ],
                                ))),
            ),
          ),

          const SizedBox(height: AppSpacing.spacing12),

          Wrap(
            spacing: AppSpacing.spacing16,
            runSpacing: AppSpacing.spacing8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.appColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing6),
                  Text(
                    l10n.wonFiftyFiftyPulls(wins),
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.appColors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing6),
                  Text(
                    l10n.lostFiftyFiftyPulls(losses),
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
