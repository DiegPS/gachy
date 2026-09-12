import 'package:flutter/material.dart';

import '../../../../domain/models/pity_status.dart';
import '../../../../domain/models/banner_type.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../ui/components/app_progress_bar.dart';

import '../../../../ui/components/app_splash_backdrop.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../l10n/game_localizations.dart';

class HeroPityCard extends StatelessWidget {
  final BannerPityInfo pityInfo;
  final String? featuredCharacterName;
  final String? canonicalItemId;
  final String? secondaryFeaturedCharacterName;
  final String? secondaryCanonicalItemId;

  const HeroPityCard({
    super.key,
    required this.pityInfo,
    this.featuredCharacterName,
    this.canonicalItemId,
    this.secondaryFeaturedCharacterName,
    this.secondaryCanonicalItemId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = Padding(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: context.appColors.goldAccentGlow,
                        borderRadius: AppRadius.border8,
                      ),
                      child: Icon(
                        Icons.auto_awesome,
                        color: context.appColors.goldAccent,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pityInfo.bannerType == BannerType.characterEvent
                                ? l10n.characterEventWish
                                : localizedBannerType(
                                    l10n,
                                    pityInfo.bannerType,
                                  ),
                            style: AppTypography.titleMedium.copyWith(
                              color: context.appColors.textPrimary,
                            ),
                          ),
                          Text(
                            pityInfo.bannerType.isGenshin
                                ? l10n.sharedCharacterPity
                                : l10n.pityForThisPool,
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              Row(
                children: [
                  if (!pityInfo.isHistoryComplete && pityInfo.currentPity > 0)
                    Tooltip(
                      message: l10n.partialHistoryPity(pityInfo.currentPity),
                      excludeFromSemantics: true,
                      child: Container(
                        margin: const EdgeInsets.only(
                          right: AppSpacing.spacing8,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spacing8,
                          vertical: AppSpacing.spacing2,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.warningBg,
                          borderRadius: AppRadius.border4,
                          border: Border.all(
                            color: context.appColors.warning.withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          l10n.partialHistory,
                          style: AppTypography.labelSmall.copyWith(
                            color: context.appColors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  AppBadge.guarantee(context, pityInfo.guaranteeState),
                  if (pityInfo.bannerType == BannerType.characterEvent) ...[
                    const SizedBox(width: AppSpacing.spacing8),
                    if (pityInfo.radianceState == RadianceState.unknown)
                      Tooltip(
                        message: l10n.radianceUnknownExplanation,
                        excludeFromSemantics: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing8,
                            vertical: AppSpacing.spacing2,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCardHover,
                            borderRadius: AppRadius.border4,
                            border: Border.all(
                              color: context.appColors.borderSubtle,
                            ),
                          ),
                          child: Text(
                            l10n.radianceUnknown,
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      Tooltip(
                        message: l10n.priorLossStreakExplanation(
                          pityInfo.radianceCount,
                        ),
                        excludeFromSemantics: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing8,
                            vertical: AppSpacing.spacing2,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCardHover,
                            borderRadius: AppRadius.border4,
                            border: Border.all(
                              color: context.appColors.borderSubtle,
                            ),
                          ),
                          child: Text(
                            l10n.lossStreak(pityInfo.radianceCount),
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing6),
                      Tooltip(
                        message: l10n.radianceStateExplanation(
                          pityInfo.radianceState.label,
                        ),
                        excludeFromSemantics: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing8,
                            vertical: AppSpacing.spacing2,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.rarity4Bg,
                            borderRadius: AppRadius.border4,
                            border: Border.all(
                              color: context.appColors.rarity4Border,
                            ),
                          ),
                          child: Text(
                            l10n.radianceState(pityInfo.radianceState.label),
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.rarity4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing24),

          // Main Hero Number
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                pityInfo.isHistoryComplete
                    ? '${pityInfo.currentPity}'
                    : '≥ ${pityInfo.currentPity}',
                style: AppTypography.numberHero.copyWith(
                  color: context.appColors.goldAccentLight,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Text(
                '/ ${pityInfo.bannerType.hardPity}',
                style: AppTypography.displayMedium.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.pullsToHardPity(pityInfo.pullsToHardPity),
                    style: AppTypography.titleSmall.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    pityInfo.pullsToSoftPity > 0
                        ? l10n.pullsToSoftPity(
                            pityInfo.pullsToSoftPity,
                            pityInfo.bannerType.softPity,
                          )
                        : l10n.inSoftPityZone,
                    style: AppTypography.bodySmall.copyWith(
                      color: pityInfo.pullsToSoftPity > 0
                          ? context.appColors.textMuted
                          : context.appColors.warning,
                      fontWeight: pityInfo.pullsToSoftPity == 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing16),

          // Progress Bar
          AppProgressBar(
            value: pityInfo.progressToHardPity,
            height: 10,
            variant: AppProgressVariant.gold,
            softPityMarker:
                pityInfo.bannerType.softPity / pityInfo.bannerType.hardPity,
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // Secondary row (4-star pity counter)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: AppSpacing.spacing10,
            ),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: AppRadius.border8,
              border: Border.all(color: context.appColors.borderSubtle),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 14,
                      color: context.appColors.rarity4,
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Text(
                      l10n.fourStarPityProgress,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: AppProgressBar(
                        value: pityInfo.progressToFourStar,
                        height: 5,
                        variant: AppProgressVariant.purple,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing12),
                    Text(
                      l10n.fourStarPityPulls(pityInfo.fourStarPity),
                      style: AppTypography.labelMedium.copyWith(
                        color: context.appColors.rarity4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (featuredCharacterName != null &&
        featuredCharacterName!.trim().isNotEmpty) {
      return AppCard(
        padding: EdgeInsets.zero,
        borderColor: context.appColors.goldAccent.withOpacity(0.3),
        hasGlow: true,
        child: AppSplashBackdrop(
          canonicalItemId: canonicalItemId,
          itemName: featuredCharacterName!.trim(),
          secondaryCanonicalItemId: secondaryCanonicalItemId,
          secondaryItemName: secondaryFeaturedCharacterName,
          imageAlignment: Alignment.centerRight,
          imageOpacity: secondaryFeaturedCharacterName == null ? 0.25 : 0.62,
          borderRadius: AppRadius.border16,
          child: body,
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: context.appColors.goldAccent.withOpacity(0.3),
      hasGlow: true,
      child: body,
    );
  }
}
