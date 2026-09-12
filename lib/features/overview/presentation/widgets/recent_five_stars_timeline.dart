import 'package:flutter/material.dart';

import '../../../../domain/models/banner_type.dart';
import '../../../../domain/models/wish.dart';
import '../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../ui/components/app_splash_backdrop.dart';
import '../../../../l10n/generated/app_localizations.dart';

class RecentFiveStarsTimeline extends StatelessWidget {
  final List<Wish> recentFiveStars;
  final ValueChanged<Wish>? onSelectWish;
  final String? server;
  final String? uid;

  const RecentFiveStarsTimeline({
    super.key,
    required this.recentFiveStars,
    this.onSelectWish,
    this.server,
    this.uid,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = AppDateTimeFormatter.of(context);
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
                    Icons.history_toggle_off,
                    size: 18,
                    color: context.appColors.goldAccent,
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  Text(
                    l10n.recentFiveStarTimeline,
                    style: AppTypography.titleSmall.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                l10n.latestFiveStarPulls(recentFiveStars.length),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),

          // Horizontal timeline cards
          if (recentFiveStars.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.spacing20,
              ),
              alignment: Alignment.center,
              child: Text(
                l10n.noFiveStarWishesForAccount,
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: [
                    for (int i = 0; i < recentFiveStars.length; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing6,
                          ),
                          child: Icon(
                            Icons.arrow_forward,
                            size: 14,
                            color: context.appColors.textMuted.withOpacity(0.5),
                          ),
                        ),
                      Expanded(
                        child: _TimelineItemCard(
                          wish: recentFiveStars[i],
                          formattedDate: formatter.serverDate(
                            recentFiveStars[i].time,
                            server: server,
                            uid: uid,
                          ),
                          onTap: () => onSelectWish?.call(recentFiveStars[i]),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _TimelineItemCard extends StatefulWidget {
  final Wish wish;
  final String formattedDate;
  final VoidCallback onTap;

  const _TimelineItemCard({
    required this.wish,
    required this.formattedDate,
    required this.onTap,
  });

  @override
  State<_TimelineItemCard> createState() => _TimelineItemCardState();
}

class _TimelineItemCardState extends State<_TimelineItemCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fallbackBanner = switch (widget.wish.bannerType) {
      BannerType.characterEvent => l10n.characterEvent,
      BannerType.weaponEvent => l10n.weaponEvent,
      BannerType.standard => l10n.standardWish,
      BannerType.chronicled => l10n.chronicledBannerShort,
      BannerType.beginner => l10n.beginnerWish,
      _ => widget.wish.bannerType.displayName,
    };
    final outcome =
        widget.wish.featuredStatus == FeaturedStatus.featured &&
            widget.wish.acquisitionContext == AcquisitionContext.unknown
        ? l10n.featuredItem
        : switch (widget.wish.result) {
            WishResult.featured =>
              widget.wish.bannerType.isEquipmentEvent
                  ? l10n.wonSeventyFiveTwentyFive
                  : l10n.wonFiftyFifty,
            WishResult.offBanner =>
              widget.wish.bannerType.isEquipmentEvent
                  ? l10n.lostSeventyFiveTwentyFive
                  : l10n.lostFiftyFifty,
            WishResult.guaranteed => l10n.guaranteed,
            WishResult.unknown => l10n.unknown,
            WishResult.notApplicable => l10n.standard,
          };
    final tooltip = l10n.timelineWishTooltip(
      widget.wish.itemName,
      widget.wish.bannerName ?? fallbackBanner,
      widget.formattedDate,
      widget.wish.pity,
      outcome,
    );

    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 200),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: AppDurations.defaultCurve,
            height: 132,
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: AppRadius.border8,
              border: Border.all(
                color: _isHovered
                    ? context.appColors.goldAccent.withOpacity(0.5)
                    : context.appColors.borderSubtle,
              ),
              boxShadow: _isHovered ? AppShadows.subtle : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: AppSplashBackdrop(
              gameId: widget.wish.gameId,
              canonicalItemId:
                  widget.wish.resolvedIdentity?.canonicalItemId ??
                  widget.wish.itemId,
              itemName: widget.wish.itemName,
              itemType: widget.wish.itemType,
              rarity: widget.wish.rarity,
              imageAlignment: Alignment.centerRight,
              imageOpacity: _isHovered ? 0.88 : 0.72,
              blendColor: _isHovered
                  ? context.appColors.surfaceCardHover
                  : context.appColors.surface,
              borderRadius: AppRadius.border8,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.spacing12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.wish.itemName,
                            style: AppTypography.titleSmall.copyWith(
                              color: context.appColors.goldAccentLight,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.spacing8),
                        const AppBadge(
                          label: '5★',
                          variant: AppBadgeVariant.rarity5,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      l10n.pityValue(widget.wish.pity),
                      style: AppTypography.numberTable.copyWith(
                        color: context.appColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    AppBadge.wishOutcome(
                      context,
                      widget.wish.result,
                      featuredStatus: widget.wish.featuredStatus,
                      acquisitionContext: widget.wish.acquisitionContext,
                      bannerType: widget.wish.bannerType,
                      isDetailedMode: true,
                      radianceResolution: widget.wish.radianceResolution,
                      radianceReviewSuggested:
                          widget.wish.radianceReviewSuggested,
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      widget.formattedDate,
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
