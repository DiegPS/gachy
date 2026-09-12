import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';
import '../../domain/models/banner_type.dart';
import '../../domain/models/pity_status.dart';
import '../../domain/models/wish.dart';
import 'app_card.dart';
import 'app_badge.dart';
import 'app_progress_bar.dart';
import 'app_splash_backdrop.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/game_localizations.dart';

class AppBannerCard extends StatelessWidget {
  final BannerPityInfo pityInfo;
  final VoidCallback? onTap;
  final VoidCallback? onConfigureFatePoints;
  final String? featuredItemId;
  final String? featuredItemName;
  final String? secondaryFeaturedItemId;
  final String? secondaryFeaturedItemName;

  const AppBannerCard({
    super.key,
    required this.pityInfo,
    this.onTap,
    this.onConfigureFatePoints,
    this.featuredItemId,
    this.featuredItemName,
    this.secondaryFeaturedItemId,
    this.secondaryFeaturedItemName,
  });

  @override
  Widget build(BuildContext context) {
    final banner = pityInfo.bannerType;
    final isWeapon = banner.isEquipmentEvent;
    final l10n = AppLocalizations.of(context);
    final bannerLabel = switch (banner) {
      BannerType.characterEvent => l10n.characterEventWish,
      BannerType.weaponEvent => l10n.weaponBannerShort,
      BannerType.standard => l10n.standardBannerShort,
      BannerType.chronicled => l10n.chronicledBannerShort,
      BannerType.beginner => l10n.beginnerBannerShort,
      _ => localizedBannerType(l10n, banner),
    };

    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isWeapon ? Icons.shield : Icons.stars,
                    size: 16,
                    color: isWeapon
                        ? context.appColors.goldAccent
                        : context.appColors.info,
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  Text(
                    bannerLabel,
                    style: AppTypography.titleSmall.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (banner.isLimitedPrimary)
                AppBadge.guarantee(context, pityInfo.guaranteeState)
              else if (banner == BannerType.weaponEvent)
                if (pityInfo.isFatePointConfigured)
                  AppBadge(
                    label: l10n.fatePointsValue(
                      pityInfo.fatePoints!,
                      pityInfo.maxFatePoints,
                    ),
                    variant: AppBadgeVariant.neutral,
                    tooltip: l10n.epitomizedPathConfiguredTooltip,
                  )
                else
                  AppBadge(
                    label: l10n.fatePointUnknown,
                    variant: AppBadgeVariant.neutral,
                    icon: Icon(Icons.help_outline, size: 12),
                    tooltip: l10n.epitomizedPathUnknownTooltip,
                  )
              else if (isWeapon)
                AppBadge.guarantee(context, pityInfo.guaranteeState)
              else
                AppBadge(
                  label: l10n.permanent,
                  variant: AppBadgeVariant.neutral,
                ),
            ],
          ),
          if (isWeapon && featuredItemName != null) ...[
            const SizedBox(height: AppSpacing.spacing6),
            Text(
              secondaryFeaturedItemName == null
                  ? featuredItemName!
                  : '$featuredItemName  ·  $secondaryFeaturedItemName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: context.appColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.spacing16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${pityInfo.currentPity}',
                style: AppTypography.numberMetric.copyWith(
                  color: context.appColors.goldAccentLight,
                ),
              ),
              Text(
                ' / ${banner.hardPity}',
                style: AppTypography.titleMedium.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                l10n.pullsLeft(pityInfo.pullsToHardPity),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing8),
          AppProgressBar(
            value: pityInfo.progressToHardPity,
            variant: isWeapon
                ? AppProgressVariant.blue
                : AppProgressVariant.gold,
            height: 6,
            softPityMarker: banner.softPity / banner.hardPity,
          ),
          const SizedBox(height: AppSpacing.spacing8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.fourStarPityValue(pityInfo.fourStarPity),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.rarity4,
                ),
              ),
              Text(
                l10n.softPityValue(banner.softPity),
                style: AppTypography.labelSmall.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ],
          ),
          if (banner == BannerType.weaponEvent) ...[
            const SizedBox(height: AppSpacing.spacing8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing8,
                vertical: AppSpacing.spacing4,
              ),
              decoration: BoxDecoration(
                color: context.appColors.surface.withOpacity(0.86),
                borderRadius: AppRadius.border4,
                border: Border.all(color: context.appColors.borderSubtle),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    pityInfo.isFatePointConfigured
                        ? l10n.epitomizedPathValue(
                            pityInfo.fatePoints!,
                            pityInfo.maxFatePoints,
                          )
                        : l10n.epitomizedPathNotConfigured,
                    style: AppTypography.labelSmall.copyWith(
                      color: pityInfo.isFatePointConfigured
                          ? context.appColors.textSecondary
                          : context.appColors.warning,
                      fontSize: 11,
                    ),
                  ),
                  if (onConfigureFatePoints != null)
                    InkWell(
                      onTap: onConfigureFatePoints,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.setCurrentFatePoint,
                          style: AppTypography.labelSmall.copyWith(
                            color: context.appColors.goldAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return AppCard(
      isInteractive: onTap != null,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: isWeapon && featuredItemName != null
          ? AppSplashBackdrop(
              canonicalItemId: featuredItemId,
              itemName: featuredItemName!,
              secondaryCanonicalItemId: secondaryFeaturedItemId,
              secondaryItemName: secondaryFeaturedItemName,
              itemType: WishItemType.weapon,
              imageOpacity: 0.88,
              child: content,
            )
          : content,
    );
  }
}
