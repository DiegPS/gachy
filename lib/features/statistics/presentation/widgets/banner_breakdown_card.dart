import 'package:flutter/material.dart';

import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../providers/statistics_provider.dart';
import '../../../../domain/models/banner_type.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BannerBreakdownCard extends StatelessWidget {
  final List<BannerStatistic> bannerStats;

  const BannerBreakdownCard({super.key, required this.bannerStats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.bannerBreakdownPerformance,
            style: AppTypography.titleSmall.copyWith(
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing16),

          for (final stat in bannerStats) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.spacing12),
              margin: const EdgeInsets.only(bottom: AppSpacing.spacing8),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: AppRadius.border8,
                border: Border.all(color: context.appColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _localizedBannerName(l10n, stat.bannerType),
                          style: AppTypography.labelLarge.copyWith(
                            color: context.appColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.wishesTrackedCount(stat.totalWishes),
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.fiveStarsCount(stat.fiveStarCount),
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.rarity5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          l10n.fourStarsCount(stat.fourStarCount),
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.rarity4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.averagePityShort(
                            stat.averagePity.toStringAsFixed(1),
                          ),
                          style: AppTypography.labelLarge.copyWith(
                            color: context.appColors.goldAccentLight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.hardPityValue(stat.bannerType.hardPity),
                          style: AppTypography.labelSmall.copyWith(
                            color: context.appColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _localizedBannerName(AppLocalizations l10n, BannerType type) =>
      switch (type) {
        BannerType.characterEvent => l10n.characterEvent,
        BannerType.weaponEvent => l10n.weaponEvent,
        BannerType.standard => l10n.standardWish,
        BannerType.chronicled => l10n.chronicledBannerShort,
        BannerType.beginner => l10n.beginnerWish,
        _ => type.displayName,
      };
}
