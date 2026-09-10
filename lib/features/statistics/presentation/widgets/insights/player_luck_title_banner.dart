import 'package:flutter/material.dart';

import '../../../../../ui/tokens/app_tokens.dart';
import '../../../../../ui/components/app_badge.dart';
import '../../../../../domain/models/curious_insights.dart';
import '../../../providers/curious_insights_provider.dart';
import '../../../../../l10n/generated/app_localizations.dart';

class PlayerLuckTitleBanner extends StatelessWidget {
  final CuriousInsightsData data;

  const PlayerLuckTitleBanner({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final titleInfo = data.playerTitle;
    final l10n = AppLocalizations.of(context);
    final (title, subtitle) = switch (titleInfo.kind) {
      PlayerTitleKind.noviceExplorer => (
        l10n.noviceExplorerTitle,
        l10n.noviceExplorerSubtitle,
      ),
      PlayerTitleKind.celestiaChosen => (
        l10n.celestiaChosenTitle,
        l10n.celestiaChosenSubtitle,
      ),
      PlayerTitleKind.honoraryBennett => (
        l10n.honoraryBennettTitle,
        l10n.honoraryBennettSubtitle,
      ),
      PlayerTitleKind.earlyPityMaster => (
        l10n.earlyPityMasterTitle,
        l10n.earlyPityMasterSubtitle,
      ),
      PlayerTitleKind.hardPityVip => (
        l10n.hardPityVipTitle,
        l10n.hardPityVipSubtitle,
      ),
      PlayerTitleKind.destinyTraveler => (
        l10n.destinyTravelerTitle,
        l10n.destinyTravelerSubtitle,
      ),
    };
    final streaks = data.streaks;
    final titleColor = switch (titleInfo.tone) {
      PlayerTitleTone.neutral => context.appColors.textSecondary,
      PlayerTitleTone.gold => context.appColors.goldAccent,
      PlayerTitleTone.danger => context.appColors.danger,
      PlayerTitleTone.success => context.appColors.success,
      PlayerTitleTone.warning => context.appColors.warning,
      PlayerTitleTone.goldLight => context.appColors.goldAccentLight,
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadius.border12,
        border: Border.all(color: titleColor.withOpacity(0.4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: titleColor.withOpacity(0.08),
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: titleColor.withOpacity(0.15),
                  borderRadius: AppRadius.border8,
                  border: Border.all(
                    color: titleColor.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(titleInfo.icon, color: titleColor, size: 24),
              ),
              const SizedBox(width: AppSpacing.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: AppTypography.titleMedium.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.spacing10),
                        AppBadge(
                          label: l10n.destinyProfile,
                          variant: AppBadgeVariant.neutral,
                          isPill: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Divider(height: 1, color: context.appColors.borderSubtle),
          const SizedBox(height: AppSpacing.spacing16),

          // Highlight metric chips row
          Wrap(
            spacing: AppSpacing.spacing12,
            runSpacing: AppSpacing.spacing8,
            children: [
              _HighlightPill(
                icon: Icons.trending_up,
                label: l10n.longestFiftyFiftyStreak,
                value: streaks.longestWinStreak > 0
                    ? l10n.victoryCount(streaks.longestWinStreak)
                    : l10n.noStreak,
                valueColor: streaks.longestWinStreak > 0
                    ? context.appColors.goldAccentLight
                    : context.appColors.textMuted,
              ),
              _HighlightPill(
                icon: Icons.bolt,
                label: l10n.earlyPullRate,
                value: l10n.percentageAndPulls(
                  streaks.earlyPullsPercentage,
                  streaks.earlyPullsCount,
                ),
                valueColor: streaks.earlyPullsPercentage >= 25.0
                    ? context.appColors.success
                    : context.appColors.textPrimary,
              ),
              _HighlightPill(
                icon: Icons.history,
                label: l10n.activeStreak,
                value: streaks.currentStreak > 0
                    ? l10n.consecutiveWins(streaks.currentStreak)
                    : (streaks.currentStreak < 0
                          ? l10n.consecutiveLosses(streaks.currentStreak.abs())
                          : l10n.inProgress),
                valueColor: streaks.currentStreak > 0
                    ? context.appColors.success
                    : (streaks.currentStreak < 0
                          ? context.appColors.danger
                          : context.appColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _HighlightPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing12,
        vertical: AppSpacing.spacing6,
      ),
      decoration: BoxDecoration(
        color: context.appColors.surfaceCardHover,
        borderRadius: AppRadius.border8,
        border: Border.all(color: context.appColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.appColors.textMuted),
          const SizedBox(width: AppSpacing.spacing6),
          Text(
            '$label: ',
            style: AppTypography.labelSmall.copyWith(
              color: context.appColors.textMuted,
            ),
          ),
          Text(
            value,
            style: AppTypography.labelSmall.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
