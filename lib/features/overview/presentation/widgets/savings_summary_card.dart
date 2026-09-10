import 'package:flutter/material.dart';

import '../../../../domain/models/resource_summary.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class SavingsSummaryCard extends StatelessWidget {
  final ResourceSummary resources;
  final VoidCallback onEdit;
  final bool hasPlannerTarget;
  final VoidCallback onOpenPlanner;

  const SavingsSummaryCard({
    super.key,
    required this.resources,
    required this.onEdit,
    required this.hasPlannerTarget,
    required this.onOpenPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.wishReserves,
                style: AppTypography.titleSmall.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
              AppIconButton(
                icon: const Icon(Icons.edit_outlined),
                size: 26,
                onPressed: onEdit,
                tooltip: l10n.editResources,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),

          // Total Executable Wishes (80 from 12,840 primos + 14 fates = 94 wishes)
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${resources.executableWishes}',
                style: AppTypography.numberHero.copyWith(
                  color: context.appColors.goldAccent,
                  fontSize: 38,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Text(
                l10n.wishesReady,
                style: AppTypography.bodyMedium.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing16),
          Divider(height: 1, color: context.appColors.borderSubtle),
          const SizedBox(height: AppSpacing.spacing12),

          // Breakdown Items
          _ResourceRow(
            label: l10n.primogems,
            amount: '${resources.rawResources.primogems}',
            subtext: l10n.approxWishes(
              resources.primogemsExactWishes.toStringAsFixed(2),
            ),
            icon: Icons.diamond_outlined,
            iconColor: context.appColors.info,
          ),
          const SizedBox(height: AppSpacing.spacing8),
          _ResourceRow(
            label: l10n.intertwinedFates,
            amount: '${resources.intertwinedFates}',
            subtext: l10n.fates,
            icon: Icons.stars,
            iconColor: context.appColors.rarity5,
          ),
          const SizedBox(height: AppSpacing.spacing8),
          _ResourceRow(
            label: l10n.masterlessStarglitter,
            amount: '${resources.starglitter}',
            subtext: l10n.approxExtraFates(
              resources.potentialStarglitterWishes,
            ),
            icon: Icons.auto_awesome_mosaic_outlined,
            iconColor: context.appColors.goldAccent,
          ),
          if (resources.genesisCrystals > 0) ...[
            const SizedBox(height: AppSpacing.spacing8),
            _ResourceRow(
              label: l10n.genesisCrystals,
              amount: '${resources.genesisCrystals}',
              subtext: l10n.approxExtraWishes(
                resources.potentialGenesisCrystalWishes,
              ),
              icon: Icons.toll_outlined,
              iconColor: context.appColors.rarity4,
            ),
          ],
          if (!hasPlannerTarget) ...[
            const SizedBox(height: AppSpacing.spacing16),
            _PlannerPrompt(onTap: onOpenPlanner),
          ],
        ],
      ),
    );
  }
}

class _PlannerPrompt extends StatelessWidget {
  final VoidCallback onTap;

  const _PlannerPrompt({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.setPlannerTarget,
      child: Material(
        color: context.appColors.surface,
        borderRadius: AppRadius.border8,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.border8,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing12,
              vertical: AppSpacing.spacing8,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: context.appColors.borderSubtle),
              borderRadius: AppRadius.border8,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 18,
                  color: context.appColors.goldAccent,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.noTargetConfigured,
                        style: AppTypography.labelMedium.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.compareReserves,
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                Text(
                  l10n.setTarget,
                  style: AppTypography.labelMedium.copyWith(
                    color: context.appColors.goldAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing4),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: context.appColors.goldAccent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResourceRow extends StatelessWidget {
  final String label;
  final String amount;
  final String subtext;
  final IconData icon;
  final Color iconColor;

  const _ResourceRow({
    required this.label,
    required this.amount,
    required this.subtext,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: AppSpacing.spacing8),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: AppTypography.numberTable.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            Text(
              subtext,
              style: AppTypography.labelSmall.copyWith(
                color: context.appColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
