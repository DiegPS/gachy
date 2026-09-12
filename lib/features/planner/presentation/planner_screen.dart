import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_metric_card.dart';
import '../providers/planner_provider.dart';
import 'widgets/target_list_view.dart';
import 'widgets/target_editor_dialog.dart';
import 'widgets/scenario_matrix_card.dart';
import 'widgets/planner_timeline_view.dart';
import 'widgets/resource_editor_dialog.dart';
import 'widgets/income_sources_dialog.dart';
import '../../accounts/providers/account_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'planner_localization.dart';

class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(plannerProvider);
    final simulation = state.simulation;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          AppSectionHeader(
            title: l10n.plannerTitle,
            subtitle: l10n.plannerSubtitle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: l10n.incomeSources,
                  icon: const Icon(Icons.tune),
                  variant: AppButtonVariant.secondary,
                  onPressed: () => IncomeSourcesDialog.show(context),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppButton(
                  label: l10n.editResources,
                  icon: const Icon(Icons.edit_outlined),
                  variant: AppButtonVariant.secondary,
                  onPressed: () =>
                      ResourceEditorDialog.show(context, state.resources),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppButton(
                  label: l10n.addTarget,
                  icon: const Icon(Icons.add),
                  variant: AppButtonVariant.primary,
                  onPressed: ref.watch(activeAccountProvider) == null
                      ? null
                      : () => TargetEditorDialog.show(context),
                ),
              ],
            ),
          ),

          // Overview metrics grid
          if (simulation != null) ...[
            if (!simulation.isChronologyValid &&
                simulation.chronologyErrorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.spacing16),
                margin: const EdgeInsets.only(bottom: AppSpacing.spacing16),
                decoration: BoxDecoration(
                  color: context.appColors.dangerBg,
                  borderRadius: AppRadius.border8,
                  border: Border.all(
                    color: context.appColors.danger.withOpacity(0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule_send,
                      color: context.appColors.danger,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.spacing12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.chronologyCausalityConflict,
                            style: AppTypography.labelLarge.copyWith(
                              color: context.appColors.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            l10n.plannerInvalidDescription,
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Row(
              children: [
                Expanded(
                  child: AppMetricCard(
                    label: l10n.immediateReserves,
                    value: l10n.pullCount(simulation.totalCurrentWishes),
                    subtext: l10n.primosAndFates(
                      state.resources.primogems,
                      state.resources.intertwinedFates,
                    ),
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(
                  child: AppMetricCard(
                    label: l10n.projectedFutureIncome,
                    value:
                        '+${l10n.pullCount(simulation.totalProjectedIncomeWishes)}',
                    subtext: l10n.fromEnabledIncomeSources,
                    icon: const Icon(Icons.trending_up),
                    valueColor: context.appColors.info,
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(
                  child: AppMetricCard(
                    label: l10n.totalAvailableWishes,
                    value: l10n.pullCount(simulation.totalAvailableWishes),
                    subtext: l10n.immediatePlusProjected,
                    icon: const Icon(Icons.stars),
                    valueColor: context.appColors.goldAccentLight,
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(
                  child: AppMetricCard(
                    label: l10n.worstCaseBudgetNeeded,
                    value: l10n.pullCount(
                      simulation.totalWorstCaseWishesNeeded,
                    ),
                    subtext: localizedOverallPlannerVerdict(l10n, simulation),
                    icon: const Icon(Icons.verified_outlined),
                    valueColor: simulation.areAllTargetsSafe
                        ? context.appColors.success
                        : context.appColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.spacing24),

            // Horizontal Timeline View
            PlannerTimelineView(simulation: simulation),
            const SizedBox(height: AppSpacing.spacing24),

            // First target scenario matrix
            if (simulation.targetResults.isNotEmpty) ...[
              ScenarioMatrixCard(planResult: simulation.targetResults.first),
              const SizedBox(height: AppSpacing.spacing24),
            ],

            // Target List
            Text(
              l10n.sequentialTargetsQueue,
              style: AppTypography.titleMedium.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing12),
            TargetListView(
              targetPlans: simulation.targetResults,
              onEditTarget: (target) =>
                  TargetEditorDialog.show(context, target: target),
              onDeleteTarget: (id) {
                ref.read(plannerProvider.notifier).deleteTarget(id);
              },
              onReorderTarget: (oldIndex, newIndex) {
                ref
                    .read(plannerProvider.notifier)
                    .reorderTarget(oldIndex, newIndex);
              },
            ),
          ],
        ],
      ),
    );
  }
}
