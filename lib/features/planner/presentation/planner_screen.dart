import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/planner_target.dart';
import '../../../domain/models/wish.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_metric_card.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/components/app_text_field.dart';
import '../providers/planner_provider.dart';
import 'widgets/target_list_view.dart';
import 'widgets/scenario_matrix_card.dart';
import 'widgets/planner_timeline_view.dart';
import 'widgets/resource_editor_dialog.dart';
import 'widgets/income_sources_dialog.dart';
import '../../accounts/providers/account_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'planner_localization.dart';

class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  void _showAddTargetDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeAccount = ref.read(activeAccountProvider);
    if (activeAccount == null) return;
    final accountId = activeAccount.internalId;
    final nameController = TextEditingController();
    WishItemType itemType = WishItemType.character;
    TargetPriority priority = TargetPriority.hardLock;
    int currentCopies = 0;
    int desiredCopies = 1;
    final now = DateTime.now();
    DateTime availableFrom = now;
    DateTime deadline = now.add(const Duration(days: 21));

    AppDialog.show(
      context: context,
      title: l10n.addPlannerTarget,
      subtitle: l10n.addPlannerTargetSubtitle,
      content: StatefulBuilder(
        builder: (ctx, setState) {
          final maxCopies = itemType == WishItemType.character ? 7 : 5;
          final copiesNeeded = (desiredCopies - currentCopies).clamp(
            0,
            maxCopies,
          );

          String copyLabel(int copies, WishItemType type) {
            if (copies == 0) return l10n.unownedCopies;
            if (type == WishItemType.character) {
              return copies == 1
                  ? 'C0 (${l10n.copyCount(1)})'
                  : 'C${copies - 1} (${l10n.copyCount(copies)})';
            } else {
              return 'R$copies (${l10n.copyCount(copies)})';
            }
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: l10n.targetName,
                hintText: l10n.targetNameHint,
                controller: nameController,
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.spacing16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.itemType,
                          style: AppTypography.labelMedium.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.spacing6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCard,
                            borderRadius: AppRadius.border8,
                            border: Border.all(
                              color: context.appColors.borderCard,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<WishItemType>(
                              value: itemType,
                              dropdownColor: context.appColors.surfaceOverlay,
                              isExpanded: true,
                              items: [
                                DropdownMenuItem(
                                  value: WishItemType.character,
                                  child: Text(l10n.character),
                                ),
                                DropdownMenuItem(
                                  value: WishItemType.weapon,
                                  child: Text(l10n.weapon),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    itemType = val;
                                    currentCopies = currentCopies.clamp(
                                      0,
                                      val == WishItemType.character ? 7 : 5,
                                    );
                                    desiredCopies = desiredCopies.clamp(
                                      1,
                                      val == WishItemType.character ? 7 : 5,
                                    );
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.currentOwnership,
                          style: AppTypography.labelMedium.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.spacing6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCard,
                            borderRadius: AppRadius.border8,
                            border: Border.all(
                              color: context.appColors.borderCard,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: currentCopies,
                              dropdownColor: context.appColors.surfaceOverlay,
                              isExpanded: true,
                              items: List.generate(
                                maxCopies + 1,
                                (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text(copyLabel(i, itemType)),
                                ),
                              ),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    currentCopies = val;
                                    if (desiredCopies <= currentCopies) {
                                      desiredCopies = (currentCopies + 1).clamp(
                                        1,
                                        maxCopies,
                                      );
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.targetGoal,
                          style: AppTypography.labelMedium.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.spacing6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCard,
                            borderRadius: AppRadius.border8,
                            border: Border.all(
                              color: context.appColors.borderCard,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: desiredCopies,
                              dropdownColor: context.appColors.surfaceOverlay,
                              isExpanded: true,
                              items: List.generate(
                                maxCopies,
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Text(copyLabel(i + 1, itemType)),
                                ),
                              ),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => desiredCopies = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.copiesNeeded,
                          style: AppTypography.labelMedium.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.spacing6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing12,
                            vertical: AppSpacing.spacing12,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCard,
                            borderRadius: AppRadius.border8,
                            border: Border.all(
                              color: context.appColors.borderCard,
                            ),
                          ),
                          child: Text(
                            l10n.copyCountNeeded(copiesNeeded),
                            style: AppTypography.titleSmall.copyWith(
                              color: context.appColors.goldAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing16),
              Text(
                l10n.priorityStrategy,
                style: AppTypography.labelMedium.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing12,
                ),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceCard,
                  borderRadius: AppRadius.border8,
                  border: Border.all(color: context.appColors.borderCard),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<TargetPriority>(
                    value: priority,
                    dropdownColor: context.appColors.surfaceOverlay,
                    isExpanded: true,
                    items: TargetPriority.values.map((p) {
                      final label = switch (p) {
                        TargetPriority.hardLock => l10n.priorityHardLock,
                        TargetPriority.optional => l10n.priorityOptional,
                        TargetPriority.oneShot => l10n.priorityOneShot,
                      };
                      final description = switch (p) {
                        TargetPriority.hardLock =>
                          l10n.priorityHardLockDescription,
                        TargetPriority.optional =>
                          l10n.priorityOptionalDescription,
                        TargetPriority.oneShot =>
                          l10n.priorityOneShotDescription,
                      };
                      return DropdownMenuItem(
                        value: p,
                        child: Text('$label — $description'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => priority = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.spacing24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: l10n.cancel,
                    variant: AppButtonVariant.ghost,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  AppButton(
                    label: l10n.saveTarget,
                    variant: AppButtonVariant.primary,
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      final newTarget = PlannerTarget(
                        id: 'target_${DateTime.now().millisecondsSinceEpoch}',
                        accountId: accountId,
                        name: name,
                        itemType: itemType,
                        currentCopies: currentCopies,
                        desiredCopies: desiredCopies,
                        priority: priority,
                        availableFrom: availableFrom,
                        deadline: deadline,
                      );
                      ref.read(plannerProvider.notifier).addTarget(newTarget);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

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
                  onPressed: () => _showAddTargetDialog(context, ref),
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
