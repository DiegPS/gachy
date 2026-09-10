import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/models/income_source.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_badge.dart';
import '../../providers/planner_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class IncomeSourcesDialog extends ConsumerWidget {
  const IncomeSourcesDialog({super.key});

  static Future<void> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.configurableIncomeSources,
      subtitle: l10n.configurableIncomeSourcesSubtitle,
      content: const IncomeSourcesDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final planner = ref.watch(plannerProvider);
    final notifier = ref.read(plannerProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing12),
          margin: const EdgeInsets.only(bottom: AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border8,
            border: Border.all(color: context.appColors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: context.appColors.goldAccent,
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Text(
                  l10n.incomeOptInExplanation,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final income in planner.incomeSources) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.spacing12),
            margin: const EdgeInsets.only(bottom: AppSpacing.spacing8),
            decoration: BoxDecoration(
              color: context.appColors.surfaceCard,
              borderRadius: AppRadius.border8,
              border: Border.all(
                color: income.isEnabled
                    ? context.appColors.borderCard
                    : context.appColors.borderSubtle.withOpacity(0.5),
              ),
            ),
            child: Row(
              children: [
                Switch(
                  value: income.isEnabled,
                  activeColor: context.appColors.goldAccent,
                  onChanged: (val) {
                    notifier.toggleIncomeSource(income.id, val);
                  },
                ),
                const SizedBox(width: AppSpacing.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        income.name,
                        style: AppTypography.titleSmall.copyWith(
                          color: income.isEnabled
                              ? context.appColors.textPrimary
                              : context.appColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacing2),
                      Text(
                        l10n.primogemsWithFrequency(
                          income.amount,
                          switch (income.frequency) {
                            IncomeFrequency.daily => l10n.incomeFrequencyDaily,
                            IncomeFrequency.perPatch =>
                              l10n.incomeFrequencyPatch,
                            IncomeFrequency.oneTime =>
                              l10n.incomeFrequencyOneTime,
                          },
                        ),
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AppBadge(
                      label: income.category,
                      variant: AppBadgeVariant.neutral,
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      switch (income.confidence) {
                        IncomeConfidence.fixedManual =>
                          l10n.incomeConfidenceManual,
                        IncomeConfidence.recurringUserEnabled =>
                          l10n.incomeConfidenceRecurring,
                        IncomeConfidence.estimated =>
                          l10n.incomeConfidenceEstimated,
                      },
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.spacing16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppButton(
              label: l10n.done,
              variant: AppButtonVariant.primary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }
}
