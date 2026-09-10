import 'package:flutter/material.dart';

import '../../../../ui/components/app_bento_column.dart';
import '../../../../ui/components/app_bento_row.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_metric_card.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../providers/statistics_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class StatsSummaryGrid extends StatelessWidget {
  final StatisticsData stats;

  const StatsSummaryGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      key: const Key('statistics_summary_bento'),
      builder: (context, constraints) {
        final cards = _secondaryCards(context);

        if (constraints.maxWidth >= 1180) {
          return AppBentoRow(
            key: const Key('statistics_summary_wide'),
            leftFlex: 4,
            rightFlex: 8,
            gap: AppSpacing.spacing16,
            left: _TotalWishesHero(stats: stats),
            right: AppBentoColumn(
              key: const Key('statistics_summary_detail_grid'),
              gap: AppSpacing.spacing16,
              top: KeyedSubtree(
                key: const Key('statistics_summary_top_row'),
                child: _threeCardRow(cards.take(3).toList()),
              ),
              bottom: KeyedSubtree(
                key: const Key('statistics_summary_bottom_row'),
                child: AppBentoRow(
                  left: cards[3],
                  right: cards[4],
                  gap: AppSpacing.spacing16,
                ),
              ),
            ),
          );
        }

        if (constraints.maxWidth >= 760) {
          return Column(
            key: const Key('statistics_summary_medium'),
            children: [
              _threeCardRow([
                _TotalWishesMetric(stats: stats),
                ...cards.take(2),
              ]),
              const SizedBox(height: AppSpacing.spacing16),
              _threeCardRow(cards.skip(2).toList()),
            ],
          );
        }

        return Column(
          key: const Key('statistics_summary_compact'),
          children: [
            _TotalWishesMetric(stats: stats),
            for (final card in cards) ...[
              const SizedBox(height: AppSpacing.spacing12),
              card,
            ],
          ],
        );
      },
    );
  }

  List<Widget> _secondaryCards(BuildContext context) => [
    AppMetricCard(
      key: const Key('statistics_average_card'),
      label: AppLocalizations.of(context).averageFiveStarPity,
      value: AppLocalizations.of(context).pullCount(stats.averageFiveStarPity),
      subtext: AppLocalizations.of(context).acrossAllBannerHistory,
      icon: const Icon(Icons.auto_awesome),
      valueColor: context.appColors.goldAccentLight,
    ),
    AppMetricCard(
      key: const Key('statistics_median_card'),
      label: AppLocalizations.of(context).medianPity,
      value: AppLocalizations.of(context).pullCount(stats.medianPity),
      subtext: AppLocalizations.of(context).halfFiveStarsByPoint,
      icon: const Icon(Icons.analytics_outlined),
    ),
    AppMetricCard(
      key: const Key('statistics_four_star_rate_card'),
      label: AppLocalizations.of(context).overallFourStarRate,
      value: stats.totalWishes > 0
          ? '${((stats.totalFourStars / stats.totalWishes) * 100).toStringAsFixed(1)}%'
          : '0.0%',
      subtext: AppLocalizations.of(context).observedRateAllWishes,
      icon: const Icon(Icons.star_outline),
      valueColor: context.appColors.rarity4,
    ),
    AppMetricCard(
      key: const Key('statistics_earliest_card'),
      label: AppLocalizations.of(context).earliestFiveStarPull,
      value: AppLocalizations.of(context).pityCount(stats.earliestFiveStar),
      subtext: AppLocalizations.of(context).luckiestRecordedArrival,
      icon: const Icon(Icons.bolt),
      valueColor: context.appColors.success,
    ),
    AppMetricCard(
      key: const Key('statistics_latest_card'),
      label: AppLocalizations.of(context).latestFiveStarPull,
      value: AppLocalizations.of(context).pityCount(stats.latestFiveStar),
      subtext: AppLocalizations.of(context).longestRecordedWait,
      icon: const Icon(Icons.warning_amber),
      valueColor: context.appColors.warning,
    ),
  ];

  Widget _threeCardRow(List<Widget> cards) {
    assert(cards.length == 3);
    return AppBentoRow(
      leftFlex: 1,
      rightFlex: 2,
      gap: AppSpacing.spacing16,
      left: cards[0],
      right: AppBentoRow(
        left: cards[1],
        right: cards[2],
        gap: AppSpacing.spacing16,
      ),
    );
  }
}

class _TotalWishesMetric extends StatelessWidget {
  final StatisticsData stats;

  const _TotalWishesMetric({required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppMetricCard(
      key: const Key('statistics_total_metric'),
      label: l10n.totalWishesTracked,
      value: '${stats.totalWishes}',
      subtext: l10n.fiveAndFourStarSummary(
        stats.totalFiveStars,
        stats.totalFourStars,
      ),
      icon: const Icon(Icons.history),
      valueColor: context.appColors.goldAccentLight,
    );
  }
}

class _TotalWishesHero extends StatelessWidget {
  final StatisticsData stats;

  const _TotalWishesHero({required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fiveStarShare = stats.totalWishes == 0
        ? 0.0
        : stats.totalFiveStars / stats.totalWishes * 100;

    return AppCard(
      key: const Key('statistics_total_hero'),
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      borderColor: context.appColors.goldAccent.withOpacity(0.42),
      backgroundColor: context.appColors.surfaceCardHover,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.appColors.goldAccentGlow,
                  borderRadius: AppRadius.border8,
                  border: Border.all(
                    color: context.appColors.goldAccent.withOpacity(0.45),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.history,
                  size: 18,
                  color: context.appColors.goldAccentLight,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              Expanded(
                child: Text(
                  l10n.totalWishesTracked,
                  style: AppTypography.titleSmall.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing20),
          Text(
            '${stats.totalWishes}',
            style: AppTypography.numberHero.copyWith(
              color: context.appColors.goldAccentLight,
            ),
          ),
          Text(
            l10n.wishesInLocalHistory,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing20),
          Divider(height: 1, color: context.appColors.borderSubtle),
          const SizedBox(height: AppSpacing.spacing16),
          _HeroFact(
            label: l10n.fiveStarPulls,
            value: '${stats.totalFiveStars}',
            color: context.appColors.rarity5,
          ),
          const SizedBox(height: AppSpacing.spacing10),
          _HeroFact(
            label: l10n.fourStarPulls,
            value: '${stats.totalFourStars}',
            color: context.appColors.rarity4,
          ),
          const SizedBox(height: AppSpacing.spacing10),
          _HeroFact(
            label: l10n.fiveStarShare,
            value: '${fiveStarShare.toStringAsFixed(1)}%',
            color: context.appColors.textPrimary,
          ),
        ],
      ),
    );
  }
}

class _HeroFact extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HeroFact({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: context.appColors.textMuted,
          ),
        ),
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
