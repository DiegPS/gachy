import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/components/app_bento_row.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/statistics_provider.dart';
import 'widgets/stats_summary_grid.dart';
import 'widgets/pity_distribution_chart.dart';
import 'widgets/fifty_fifty_rate_card.dart';
import 'widgets/banner_breakdown_card.dart';
import 'widgets/insights/curious_insights_section.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statisticsProvider);
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            title: l10n.statisticsTitle,
            subtitle: l10n.statisticsSubtitle,
          ),

          // High level metrics grid
          StatsSummaryGrid(stats: stats),

          const SizedBox(height: AppSpacing.spacing24),

          // Primary analytical bento: the distribution remains the visual lead.
          LayoutBuilder(
            key: const Key('statistics_primary_bento'),
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 960;

              if (isWide) {
                return AppBentoRow(
                  key: const Key('statistics_primary_wide'),
                  leftFlex: 7,
                  rightFlex: 5,
                  gap: AppSpacing.spacing16,
                  left: KeyedSubtree(
                    key: const Key('statistics_distribution_panel'),
                    child: PityDistributionChart(
                      buckets: stats.distributionBuckets,
                    ),
                  ),
                  right: KeyedSubtree(
                    key: const Key('statistics_fifty_fifty_panel'),
                    child: FiftyFiftyRateCard(
                      wins: stats.fiftyFiftyWins,
                      losses: stats.fiftyFiftyLosses,
                      winRate: stats.winRatePercentage,
                    ),
                  ),
                );
              } else {
                return Column(
                  children: [
                    KeyedSubtree(
                      key: const Key('statistics_distribution_panel'),
                      child: PityDistributionChart(
                        buckets: stats.distributionBuckets,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing16),
                    KeyedSubtree(
                      key: const Key('statistics_fifty_fifty_panel'),
                      child: FiftyFiftyRateCard(
                        wins: stats.fiftyFiftyWins,
                        losses: stats.fiftyFiftyLosses,
                        winRate: stats.winRatePercentage,
                      ),
                    ),
                  ],
                );
              }
            },
          ),

          const SizedBox(height: AppSpacing.spacing24),

          // Banner Breakdown Performance
          BannerBreakdownCard(bannerStats: stats.bannerStatistics),

          const SizedBox(height: AppSpacing.spacing32),

          // Teyvat Trivia & Curious Insights
          const CuriousInsightsSection(),
        ],
      ),
    );
  }
}
