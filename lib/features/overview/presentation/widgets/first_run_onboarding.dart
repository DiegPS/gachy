import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/tokens/app_tokens.dart';

class FirstRunOnboarding extends StatelessWidget {
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback? onCreateManual;

  const FirstRunOnboarding({
    super.key,
    this.onSyncFromGenshin,
    this.onImportUigf,
    required this.onCreateManual,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.spacing24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Container(
                key: const Key('overview-onboarding'),
                padding: const EdgeInsets.all(AppSpacing.spacing24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.appColors.surfaceCard,
                      context.appColors.surface,
                    ],
                  ),
                  borderRadius: AppRadius.border16,
                  border: Border.all(color: context.appColors.borderCard),
                  boxShadow: AppShadows.card,
                ),
                child: LayoutBuilder(
                  builder: (context, content) {
                    final wide = content.maxWidth >= 880;
                    final introduction = _Introduction(
                      onSyncFromGenshin: onSyncFromGenshin,
                      onImportUigf: onImportUigf,
                      onCreateManual: onCreateManual,
                    );
                    final illustration = const _DataFlowIllustration();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 5, child: introduction),
                              const SizedBox(width: AppSpacing.spacing32),
                              Expanded(flex: 7, child: illustration),
                            ],
                          )
                        else ...[
                          introduction,
                          const SizedBox(height: AppSpacing.spacing24),
                          illustration,
                        ],
                        const SizedBox(height: AppSpacing.spacing20),
                        _Benefits(wide: content.maxWidth >= 760),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Introduction extends StatelessWidget {
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback? onCreateManual;

  const _Introduction({
    required this.onSyncFromGenshin,
    required this.onImportUigf,
    required this.onCreateManual,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing10,
            vertical: AppSpacing.spacing6,
          ),
          decoration: BoxDecoration(
            color: context.appColors.goldAccentGlow,
            borderRadius: AppRadius.borderFull,
            border: Border.all(
              color: context.appColors.goldAccent.withOpacity(0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome,
                size: 14,
                color: context.appColors.goldAccent,
              ),
              const SizedBox(width: AppSpacing.spacing6),
              Flexible(
                child: Text(
                  l10n.onboardingEyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.goldAccent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.spacing16),
        Text(
          l10n.onboardingTitle,
          style: AppTypography.displayLarge.copyWith(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing10),
        Text(
          l10n.onboardingBody,
          style: AppTypography.bodyLarge.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_outline,
              size: 16,
              color: context.appColors.success,
            ),
            const SizedBox(width: AppSpacing.spacing8),
            Expanded(
              child: Text(
                l10n.onboardingPrivacy,
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing20),
        AppButton(
          label: l10n.onboardingPrimaryAction,
          icon: const Icon(Icons.manage_search),
          size: AppButtonSize.large,
          isFullWidth: true,
          onPressed: onSyncFromGenshin,
        ),
        const SizedBox(height: AppSpacing.spacing8),
        Text(
          l10n.onboardingLocalHint,
          style: AppTypography.bodySmall.copyWith(
            color: context.appColors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing16),
        Text(
          l10n.onboardingOtherWays,
          style: AppTypography.labelMedium.copyWith(
            color: context.appColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: l10n.importExistingUigf,
              icon: const Icon(Icons.file_upload_outlined),
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.compact,
              isFullWidth: true,
              onPressed: onImportUigf,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            AppButton(
              label: l10n.createAccountManually,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.compact,
              isFullWidth: true,
              onPressed: onCreateManual,
            ),
          ],
        ),
      ],
    );
  }
}

class _DataFlowIllustration extends StatelessWidget {
  const _DataFlowIllustration();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: l10n.onboardingIllustrationDescription,
      child: SizedBox(
        height: 292,
        child: Image.asset(
          'assets/onboarding/wishi_data_flow.png',
          key: const Key('onboarding-data-flow-image'),
          fit: BoxFit.contain,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  final bool wide;

  const _Benefits({required this.wide});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = [
      _BenefitCard(
        icon: Icons.sync_rounded,
        color: context.appColors.info,
        title: l10n.onboardingSyncTitle,
        body: l10n.onboardingSyncBody,
      ),
      _BenefitCard(
        icon: Icons.insights_outlined,
        color: context.appColors.rarity4,
        title: l10n.onboardingPityTitle,
        body: l10n.onboardingPityBody,
      ),
      _BenefitCard(
        icon: Icons.inventory_2_outlined,
        color: context.appColors.goldAccent,
        title: l10n.onboardingArchiveTitle,
        body: l10n.onboardingArchiveBody,
      ),
    ];

    if (!wide) {
      return Column(
        children: [
          for (var index = 0; index < cards.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.spacing10),
            cards[index],
          ],
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < cards.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.spacing12),
            Expanded(child: cards[index]),
          ],
        ],
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _BenefitCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing12),
      decoration: BoxDecoration(
        color: context.appColors.backgroundElevated.withOpacity(0.72),
        borderRadius: AppRadius.border12,
        border: Border.all(color: context.appColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: AppRadius.border8,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppSpacing.spacing10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing4),
                Text(
                  body,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
