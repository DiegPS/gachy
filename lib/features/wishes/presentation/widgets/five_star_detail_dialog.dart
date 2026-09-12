import 'package:flutter/material.dart';

import '../../../../domain/models/wish.dart';
import '../../../../domain/models/banner_type.dart';
import '../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_item_avatar.dart';

import '../../../../ui/components/app_splash_backdrop.dart';
import '../../../../l10n/generated/app_localizations.dart';

typedef RadianceResolutionChanged = Future<void> Function(
  RadianceResolution resolution,
);
typedef AcquisitionContextChanged = Future<void> Function(
  AcquisitionContext acquisitionContext,
);

class FiveStarDetailDialog extends StatefulWidget {
  final Wish wish;
  final RadianceResolutionChanged? onRadianceResolutionChanged;
  final AcquisitionContextChanged? onAcquisitionContextChanged;
  final String? server;
  final String? uid;

  const FiveStarDetailDialog({
    super.key,
    required this.wish,
    this.onRadianceResolutionChanged,
    this.onAcquisitionContextChanged,
    this.server,
    this.uid,
  });

  static Future<void> show(
    BuildContext context,
    Wish wish, {
    RadianceResolutionChanged? onRadianceResolutionChanged,
    AcquisitionContextChanged? onAcquisitionContextChanged,
    String? server,
    String? uid,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.fiveStarWishInspection,
      subtitle: l10n.chainAndGuaranteeHistory,
      maxWidth: 620.0,
      content: FiveStarDetailDialog(
        wish: wish,
        onRadianceResolutionChanged: onRadianceResolutionChanged,
        onAcquisitionContextChanged: onAcquisitionContextChanged,
        server: server,
        uid: uid,
      ),
    );
  }

  @override
  State<FiveStarDetailDialog> createState() => _FiveStarDetailDialogState();
}

class _FiveStarDetailDialogState extends State<FiveStarDetailDialog> {
  late RadianceResolution _radianceResolution;
  late AcquisitionContext _acquisitionContext;
  late final bool _isAcquisitionReview;
  bool _isSavingRadiance = false;
  bool _isSavingAcquisition = false;

  Wish get wish => widget.wish;

  @override
  void initState() {
    super.initState();
    _radianceResolution = wish.radianceResolution;
    _acquisitionContext = wish.acquisitionContext;
    final isCrossGameEvent =
        !wish.bannerType.isGenshin &&
        (wish.bannerType.isLimitedPrimary || wish.bannerType.isEquipmentEvent);
    _isAcquisitionReview =
        (wish.featuredStatus == FeaturedStatus.featured ||
            (isCrossGameEvent &&
                wish.featuredStatus == FeaturedStatus.unknown)) &&
        wish.acquisitionContext == AcquisitionContext.unknown;
  }

  Future<void> _setAcquisitionContext(
    AcquisitionContext acquisitionContext,
  ) async {
    final callback = widget.onAcquisitionContextChanged;
    if (callback == null || _isSavingAcquisition) return;
    setState(() => _isSavingAcquisition = true);
    try {
      await callback(acquisitionContext);
      if (mounted) setState(() => _acquisitionContext = acquisitionContext);
    } finally {
      if (mounted) setState(() => _isSavingAcquisition = false);
    }
  }

  Future<void> _setRadianceResolution(RadianceResolution resolution) async {
    final callback = widget.onRadianceResolutionChanged;
    if (callback == null || _isSavingRadiance) return;
    setState(() => _isSavingRadiance = true);
    try {
      await callback(resolution);
      if (mounted) setState(() => _radianceResolution = resolution);
    } finally {
      if (mounted) setState(() => _isSavingRadiance = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = AppDateTimeFormatter.of(context);
    final nextGuaranteeLabel = switch (wish.featuredStatus) {
      FeaturedStatus.featured =>
        wish.bannerType.isEquipmentEvent
            ? l10n.seventyFiveTwentyFiveReset
            : l10n.fiftyFiftyReset,
      FeaturedStatus.offBanner => l10n.nextFiveStarGuaranteed,
      FeaturedStatus.unknown => l10n.guaranteeUnknown,
      FeaturedStatus.notApplicable => l10n.standard,
    };
    final canonicalId = wish.resolvedIdentity?.canonicalItemId ?? wish.itemId;
    final resolvedWish = wish.copyWith(acquisitionContext: _acquisitionContext);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top banner showcase card with Splash Art backdrop
        AppSplashBackdrop(
          gameId: wish.gameId,
          canonicalItemId: canonicalId,
          itemName: wish.itemName,
          itemType: wish.itemType,
          rarity: 5,
          height: 110.0,
          blendColor: context.appColors.surfaceActive,
          borderRadius: AppRadius.border12,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: AppSpacing.spacing12,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.border12,
              border: Border.all(color: context.appColors.rarity5Border),
            ),
            child: Row(
              children: [
                AppItemAvatar(
                  gameId: wish.gameId,
                  canonicalItemId: canonicalId,
                  itemName: wish.itemName,
                  rarity: 5,
                  itemType: wish.itemType,
                  size: AppItemAvatarSize.medium,
                ),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        wish.itemName,
                        style: AppTypography.titleLarge.copyWith(
                          color: context.appColors.goldAccentLight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacing4),
                      Text(
                        wish.bannerName ??
                            _localizedBannerName(l10n, wish.bannerType),
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppBadge(
                  label: l10n.fiveStarRarity,
                  variant: AppBadgeVariant.rarity5,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.spacing20),

        // Inspection Details Grid
        _DetailRow(
          label: l10n.obtainedAtPity,
          value: l10n.pullCount(wish.pity),
          highlight: true,
        ),
        Divider(height: 16, color: context.appColors.borderSubtle),
        _DetailRow(
          label: l10n.pullResult,
          value: '',
          badge: AppBadge.wishOutcome(
            context,
            resolvedWish.result,
            featuredStatus: wish.featuredStatus,
            acquisitionContext: _acquisitionContext,
            bannerType: wish.bannerType,
            isDetailedMode: true,
            radianceResolution: _radianceResolution,
            radianceReviewSuggested: wish.radianceReviewSuggested,
          ),
        ),
        if (_isAcquisitionReview) ...[
          const SizedBox(height: AppSpacing.spacing16),
          _AcquisitionConfirmationCard(
            itemName: wish.itemName,
            bannerType: wish.bannerType,
            acquisitionContext: _acquisitionContext,
            isSaving: _isSavingAcquisition,
            enabled: widget.onAcquisitionContextChanged != null,
            classifyUnknownItem: wish.featuredStatus == FeaturedStatus.unknown,
            onWon: () => _setAcquisitionContext(
              AcquisitionContext.nonGuaranteedFeatured,
            ),
            onGuaranteed: () =>
                _setAcquisitionContext(AcquisitionContext.guaranteed),
            onLost: () =>
                _setAcquisitionContext(AcquisitionContext.offBannerLoss),
          ),
        ],
        if (_showsRadianceConfirmation) ...[
          const SizedBox(height: AppSpacing.spacing16),
          _RadianceConfirmationCard(
            itemName: wish.itemName,
            resolution: _radianceResolution,
            isSaving: _isSavingRadiance,
            enabled: widget.onRadianceResolutionChanged != null,
            onConfirm: () =>
                _setRadianceResolution(RadianceResolution.confirmed),
            onDeny: () =>
                _setRadianceResolution(RadianceResolution.notTriggered),
          ),
        ],
        Divider(height: 16, color: context.appColors.borderSubtle),
        _DetailRow(
          label: l10n.previousFiveStarInChain,
          value: wish.previousFiveStarName ?? l10n.noneRecordedInHistory,
        ),
        Divider(height: 16, color: context.appColors.borderSubtle),
        _DetailRow(
          label: l10n.nextPullGuaranteeState,
          value: nextGuaranteeLabel,
          highlight: wish.featuredStatus == FeaturedStatus.offBanner,
        ),
        Divider(height: 16, color: context.appColors.borderSubtle),
        _DetailRow(
          label: l10n.pullTimestamp,
          value:
              '${dateFormat.serverDateTime(wish.time, server: widget.server, uid: widget.uid)} · ${l10n.serverTime}',
        ),
        Divider(height: 16, color: context.appColors.borderSubtle),
        _DetailRow(
          label: l10n.importSource,
          value: _localizedSource(l10n, wish.source),
        ),

        const SizedBox(height: AppSpacing.spacing24),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppButton(
              label: l10n.close,
              variant: AppButtonVariant.primary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }

  bool get _showsRadianceConfirmation =>
      wish.acquisitionContext == AcquisitionContext.nonGuaranteedFeatured &&
      ((_radianceResolution == RadianceResolution.possible &&
              wish.radianceReviewSuggested) ||
          _radianceResolution == RadianceResolution.confirmed ||
          _radianceResolution == RadianceResolution.notTriggered);

  String _localizedBannerName(AppLocalizations l10n, BannerType type) =>
      switch (type) {
        BannerType.characterEvent => l10n.characterEvent,
        BannerType.weaponEvent => l10n.weaponEvent,
        BannerType.standard => l10n.standardWish,
        BannerType.chronicled => l10n.chronicledBannerShort,
        BannerType.beginner => l10n.beginnerWish,
        _ => type.displayName,
      };

  String _localizedSource(AppLocalizations l10n, WishSource source) =>
      switch (source) {
        WishSource.automatic => l10n.sourceAutomatic,
        WishSource.uigf => l10n.sourceImport,
        WishSource.paimonBackup => l10n.sourcePaimonBackup,
        WishSource.manual => l10n.sourceManual,
        WishSource.appBackup => l10n.sourceBackupRestore,
      };
}

class _AcquisitionConfirmationCard extends StatelessWidget {
  final String itemName;
  final BannerType bannerType;
  final AcquisitionContext acquisitionContext;
  final bool isSaving;
  final bool enabled;
  final VoidCallback onWon;
  final VoidCallback onGuaranteed;
  final VoidCallback onLost;
  final bool classifyUnknownItem;

  const _AcquisitionConfirmationCard({
    required this.itemName,
    required this.bannerType,
    required this.acquisitionContext,
    required this.isSaving,
    required this.enabled,
    required this.onWon,
    required this.onGuaranteed,
    required this.onLost,
    required this.classifyUnknownItem,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ratio = bannerType.isEquipmentEvent ? '75/25' : '50/50';
    final won = acquisitionContext == AcquisitionContext.nonGuaranteedFeatured;
    final guaranteed = acquisitionContext == AcquisitionContext.guaranteed;
    final lost = acquisitionContext == AcquisitionContext.offBannerLoss;

    return Semantics(
      container: true,
      label: l10n.acquisitionConfirmationSemantics(itemName),
      child: Container(
        key: const Key('acquisition-confirmation-card'),
        padding: const EdgeInsets.all(AppSpacing.spacing12),
        decoration: BoxDecoration(
          color: context.appColors.successBg,
          borderRadius: AppRadius.border8,
          border: Border.all(color: context.appColors.success.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.help_outline,
                  size: 18,
                  color: context.appColors.success,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                Expanded(
                  child: Text(
                    classifyUnknownItem
                        ? l10n.crossGameOutcomeQuestion(itemName)
                        : l10n.acquisitionQuestion(itemName),
                    style: AppTypography.labelLarge.copyWith(
                      color: context.appColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              classifyUnknownItem
                  ? l10n.crossGameOutcomeExplanation
                  : l10n.acquisitionEvidenceExplanation,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing12),
            Wrap(
              spacing: AppSpacing.spacing8,
              runSpacing: AppSpacing.spacing8,
              children: [
                AppButton(
                  key: const Key('confirm-acquisition-win-button'),
                  label: won
                      ? l10n.acquisitionWonChecked(ratio)
                      : l10n.acquisitionWon(ratio),
                  icon: const Icon(Icons.auto_awesome),
                  size: AppButtonSize.compact,
                  variant: won
                      ? AppButtonVariant.primary
                      : AppButtonVariant.goldOutline,
                  isLoading: isSaving && !guaranteed,
                  onPressed: enabled && !isSaving ? onWon : null,
                ),
                AppButton(
                  key: const Key('confirm-acquisition-guaranteed-button'),
                  label: guaranteed
                      ? l10n.acquisitionGuaranteedChecked
                      : l10n.acquisitionGuaranteed,
                  size: AppButtonSize.compact,
                  variant: guaranteed
                      ? AppButtonVariant.secondary
                      : AppButtonVariant.ghost,
                  isLoading: isSaving && !won,
                  onPressed: enabled && !isSaving ? onGuaranteed : null,
                ),
                if (classifyUnknownItem)
                  AppButton(
                    key: const Key('confirm-acquisition-loss-button'),
                    label: lost
                        ? l10n.acquisitionLostChecked(ratio)
                        : l10n.acquisitionLost(ratio),
                    size: AppButtonSize.compact,
                    variant: lost
                        ? AppButtonVariant.secondary
                        : AppButtonVariant.ghost,
                    isLoading: isSaving && lost,
                    onPressed: enabled && !isSaving ? onLost : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RadianceConfirmationCard extends StatelessWidget {
  final String itemName;
  final RadianceResolution resolution;
  final bool isSaving;
  final bool enabled;
  final VoidCallback onConfirm;
  final VoidCallback onDeny;

  const _RadianceConfirmationCard({
    required this.itemName,
    required this.resolution,
    required this.isSaving,
    required this.enabled,
    required this.onConfirm,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = resolution == RadianceResolution.confirmed;
    final isDenied = resolution == RadianceResolution.notTriggered;
    final prompt = isConfirmed
        ? l10n.pinkAnimationConfirmed(itemName)
        : isDenied
        ? l10n.normalGoldConfirmed(itemName)
        : l10n.radianceQuestion(itemName);

    return Semantics(
      container: true,
      label: l10n.radianceConfirmationSemantics(itemName),
      child: Container(
        key: const Key('radiance-confirmation-card'),
        padding: const EdgeInsets.all(AppSpacing.spacing12),
        decoration: BoxDecoration(
          color: context.appColors.radianceBg,
          borderRadius: AppRadius.border8,
          border: Border.all(color: context.appColors.radianceBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: context.appColors.radiance,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                Expanded(
                  child: Text(
                    prompt,
                    style: AppTypography.labelLarge.copyWith(
                      color: context.appColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.radianceEvidenceExplanation,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing12),
            Row(
              children: [
                AppButton(
                  key: const Key('confirm-radiance-button'),
                  label: isConfirmed
                      ? l10n.pinkAnimationChecked
                      : l10n.yesPinkAnimation,
                  icon: const Icon(Icons.auto_awesome),
                  size: AppButtonSize.compact,
                  variant: isConfirmed
                      ? AppButtonVariant.primary
                      : AppButtonVariant.goldOutline,
                  isLoading: isSaving && !isDenied,
                  onPressed: enabled && !isSaving ? onConfirm : null,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppButton(
                  key: const Key('deny-radiance-button'),
                  label: isDenied ? l10n.normalGoldChecked : l10n.noNormalGold,
                  size: AppButtonSize.compact,
                  variant: isDenied
                      ? AppButtonVariant.secondary
                      : AppButtonVariant.ghost,
                  onPressed: enabled && !isSaving ? onDeny : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? badge;
  final bool highlight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.badge,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        if (badge != null)
          badge!
        else
          Text(
            value,
            style: AppTypography.labelLarge.copyWith(
              color: highlight
                  ? context.appColors.goldAccentLight
                  : context.appColors.textPrimary,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
      ],
    );
  }
}
