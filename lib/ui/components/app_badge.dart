import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';
import '../../domain/models/pity_status.dart';
import '../../domain/models/wish.dart';
import '../../domain/models/banner_type.dart';
import '../../l10n/generated/app_localizations.dart';

enum AppBadgeVariant {
  rarity5,
  rarity4,
  rarity3,
  radiance,
  gold,
  success,
  warning,
  danger,
  neutral,
}

class AppBadge extends StatelessWidget {
  final String label;
  final Widget? icon;
  final AppBadgeVariant variant;
  final String? tooltip;
  final bool isPill;

  const AppBadge({
    super.key,
    required this.label,
    this.icon,
    this.variant = AppBadgeVariant.neutral,
    this.tooltip,
    this.isPill = false,
  });

  factory AppBadge.rarity(int rarity) {
    if (rarity == 5) {
      return const AppBadge(label: '5★', variant: AppBadgeVariant.rarity5);
    } else if (rarity == 4) {
      return const AppBadge(label: '4★', variant: AppBadgeVariant.rarity4);
    } else {
      return const AppBadge(label: '3★', variant: AppBadgeVariant.rarity3);
    }
  }

  factory AppBadge.guarantee(BuildContext context, GuaranteeState state) {
    final l10n = AppLocalizations.of(context);
    switch (state) {
      case GuaranteeState.guaranteed:
        return AppBadge(
          label: l10n.guaranteed,
          variant: AppBadgeVariant.gold,
          icon: const Icon(Icons.verified, size: 12),
          tooltip: l10n.guaranteedTooltip,
        );
      case GuaranteeState.notGuaranteed:
        return AppBadge(
          label: '50/50',
          variant: AppBadgeVariant.warning,
          icon: const Icon(Icons.shuffle, size: 12),
          tooltip: l10n.fiftyFiftyTooltip,
        );
      case GuaranteeState.unknown:
        return AppBadge(
          label: l10n.guaranteeUnknown,
          variant: AppBadgeVariant.neutral,
          icon: const Icon(Icons.help_outline, size: 12),
          tooltip: l10n.guaranteeUnknownTooltip,
        );
    }
  }

  factory AppBadge.wishOutcome(
    BuildContext context,
    WishResult result, {
    FeaturedStatus? featuredStatus,
    AcquisitionContext? acquisitionContext,
    BannerType? bannerType,
    bool isDetailedMode = false,
    RadianceResolution radianceResolution = RadianceResolution.notApplicable,
    bool radianceReviewSuggested = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final isWeapon = bannerType == BannerType.weaponEvent;
    if (radianceResolution == RadianceResolution.confirmed) {
      return AppBadge(
        label: l10n.capturingRadiance,
        variant: AppBadgeVariant.radiance,
        icon: Icon(Icons.auto_awesome, size: 12),
        tooltip: l10n.capturingRadianceTooltip,
      );
    }

    if (radianceResolution == RadianceResolution.possible &&
        radianceReviewSuggested) {
      return AppBadge(
        label: l10n.possibleRadiance,
        variant: AppBadgeVariant.radiance,
        icon: Icon(Icons.help_outline, size: 12),
        tooltip: l10n.possibleRadianceTooltip,
      );
    }

    // A featured item and the way it was acquired are independent facts. The
    // first visible 5-star can be proven featured while its preceding
    // guarantee state remains unknowable. Do not flatten that truthful state
    // into the misleading generic "Unknown" badge.
    if (featuredStatus == FeaturedStatus.featured &&
        acquisitionContext == AcquisitionContext.unknown) {
      return AppBadge(
        label: isWeapon
            ? l10n.confirmSeventyFiveTwentyFiveOutcome
            : l10n.confirmFiftyFiftyOutcome,
        variant: AppBadgeVariant.success,
        icon: const Icon(Icons.help_outline, size: 12),
        tooltip: isWeapon
            ? l10n.featuredUnknownWeaponAcquisitionTooltip
            : l10n.featuredUnknownAcquisitionTooltip,
      );
    }

    if (!isDetailedMode) {
      // Standard / All-rarities mode: 2-color fast-scan logic (Green vs Red)
      switch (result) {
        case WishResult.featured:
          return AppBadge(
            label: isWeapon
                ? l10n.wonSeventyFiveTwentyFive
                : l10n.wonFiftyFifty,
            variant: AppBadgeVariant.gold,
          );
        case WishResult.guaranteed:
          return AppBadge(
            label: l10n.guaranteed,
            variant: AppBadgeVariant.success,
          );
        case WishResult.offBanner:
          return AppBadge(
            label: isWeapon
                ? l10n.lostSeventyFiveTwentyFive
                : l10n.lostFiftyFifty,
            variant: AppBadgeVariant.danger,
          );
        case WishResult.notApplicable:
          return AppBadge(
            label: l10n.standard,
            variant: AppBadgeVariant.neutral,
          );
        case WishResult.unknown:
          return AppBadge(
            label: l10n.unknown,
            variant: AppBadgeVariant.warning,
          );
      }
    } else {
      // 5★ Only / Detailed inspection mode: 3 distinct visual states
      // Won 50/50 is the pinnacle of gacha luck: stellar gold with sparkles ✨
      switch (result) {
        case WishResult.featured:
          return AppBadge(
            label: isWeapon
                ? l10n.wonSeventyFiveTwentyFive
                : l10n.wonFiftyFifty,
            variant: AppBadgeVariant.gold,
            icon: Icon(Icons.auto_awesome, size: 12),
            tooltip: isWeapon
                ? l10n.wonSeventyFiveTwentyFiveTooltip
                : l10n.wonFiftyFiftyTooltip,
          );
        case WishResult.guaranteed:
          return AppBadge(
            label: l10n.guaranteed,
            variant: AppBadgeVariant.success,
            icon: Icon(Icons.verified_outlined, size: 12),
            tooltip: l10n.guaranteedPullTooltip,
          );
        case WishResult.offBanner:
          return AppBadge(
            label: isWeapon
                ? l10n.lostSeventyFiveTwentyFive
                : l10n.lostFiftyFifty,
            variant: AppBadgeVariant.danger,
            icon: Icon(Icons.cancel_outlined, size: 12),
            tooltip: isWeapon
                ? l10n.lostSeventyFiveTwentyFiveTooltip
                : l10n.lostFiftyFiftyTooltip,
          );
        case WishResult.notApplicable:
          return AppBadge(
            label: l10n.standard,
            variant: AppBadgeVariant.neutral,
            tooltip: l10n.standardWishTooltip,
          );
        case WishResult.unknown:
          return AppBadge(
            label: l10n.unknown,
            variant: AppBadgeVariant.warning,
            icon: Icon(Icons.help_outline, size: 12),
          );
      }
    }
  }

  Color _getBackgroundColor(BuildContext context) {
    switch (variant) {
      case AppBadgeVariant.rarity5:
        return context.appColors.rarity5Bg;
      case AppBadgeVariant.rarity4:
        return context.appColors.rarity4Bg;
      case AppBadgeVariant.rarity3:
        return context.appColors.rarity3Bg;
      case AppBadgeVariant.radiance:
        return context.appColors.radianceBg;
      case AppBadgeVariant.gold:
        return context.appColors.goldAccentGlow;
      case AppBadgeVariant.success:
        return context.appColors.successBg;
      case AppBadgeVariant.warning:
        return context.appColors.warningBg;
      case AppBadgeVariant.danger:
        return context.appColors.dangerBg;
      case AppBadgeVariant.neutral:
        return context.appColors.surfaceCardHover;
    }
  }

  Color _getTextColor(BuildContext context) {
    switch (variant) {
      case AppBadgeVariant.rarity5:
        return context.appColors.rarity5;
      case AppBadgeVariant.rarity4:
        return context.appColors.rarity4;
      case AppBadgeVariant.rarity3:
        return context.appColors.rarity3;
      case AppBadgeVariant.radiance:
        return context.appColors.radiance;
      case AppBadgeVariant.gold:
        return context.appColors.goldAccentLight;
      case AppBadgeVariant.success:
        return context.appColors.success;
      case AppBadgeVariant.warning:
        return context.appColors.warning;
      case AppBadgeVariant.danger:
        return context.appColors.danger;
      case AppBadgeVariant.neutral:
        return context.appColors.textSecondary;
    }
  }

  Border _getBorder(BuildContext context) {
    Color borderColor;
    switch (variant) {
      case AppBadgeVariant.rarity5:
        borderColor = context.appColors.rarity5Border;
        break;
      case AppBadgeVariant.rarity4:
        borderColor = context.appColors.rarity4Border;
        break;
      case AppBadgeVariant.rarity3:
        borderColor = context.appColors.rarity3Border;
        break;
      case AppBadgeVariant.radiance:
        borderColor = context.appColors.radianceBorder;
        break;
      case AppBadgeVariant.gold:
        borderColor = context.appColors.goldAccent.withOpacity(0.6);
        break;
      case AppBadgeVariant.success:
        borderColor = context.appColors.success.withOpacity(0.5);
        break;
      case AppBadgeVariant.warning:
        borderColor = context.appColors.warning.withOpacity(0.5);
        break;
      case AppBadgeVariant.danger:
        borderColor = context.appColors.danger.withOpacity(0.5);
        break;
      case AppBadgeVariant.neutral:
        borderColor = context.appColors.borderSubtle;
        break;
    }
    return Border.all(color: borderColor, width: 1);
  }

  @override
  Widget build(BuildContext context) {
    final textColor = _getTextColor(context);
    final child = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing8,
        vertical: AppSpacing.spacing2,
      ),
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        borderRadius: isPill ? AppRadius.borderFull : AppRadius.border4,
        border: _getBorder(context),
        boxShadow:
            variant == AppBadgeVariant.gold ||
                variant == AppBadgeVariant.radiance
            ? [
                BoxShadow(
                  color: context.appColors.goldAccent.withOpacity(0.18),
                  blurRadius: 6,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            IconTheme(
              data: IconThemeData(color: textColor, size: 12),
              child: icon!,
            ),
            const SizedBox(width: AppSpacing.spacing4),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        excludeFromSemantics: true,
        child: child,
      );
    }
    return child;
  }
}
