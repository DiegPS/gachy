import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/models/income_source.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_toast.dart';
import '../../providers/planner_provider.dart';
import '../../../accounts/providers/account_provider.dart';
import 'income_editor_dialog.dart';

class IncomeSourcesDialog extends ConsumerWidget {
  const IncomeSourcesDialog({super.key});

  static Future<void> show(BuildContext context) => AppDialog.show(
    context: context,
    title: AppLocalizations.of(context).configurableIncomeSources,
    subtitle: AppLocalizations.of(context).configurableIncomeSourcesSubtitle,
    maxWidth: 680,
    content: const IncomeSourcesDialog(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sources = ref.watch(incomeSourcesProvider);
    Future<void> execute(Future<void> Function() action) async {
      try {
        await action();
      } catch (_) {
        if (context.mounted) {
          AppToast.show(
            context,
            message: l10n.plannerSaveFailed,
            type: AppToastType.error,
          );
        }
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.incomeOptInExplanation),
        const SizedBox(height: 12),
        sources.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => AppButton(
            label: l10n.retry,
            onPressed: () => ref.invalidate(incomeSourcesProvider),
          ),
          data: (items) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.incomeEmpty),
                ),
              for (final income in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Switch(
                    value: income.isEnabled,
                    onChanged: (value) => execute(
                      () => ref
                          .read(plannerProvider.notifier)
                          .saveIncomeSource(
                            ref.read(activeAccountIdProvider),
                            income.copyWith(isEnabled: value),
                          ),
                    ),
                  ),
                  title: Text(income.name),
                  subtitle: Text(
                    l10n.primogemsWithFrequency(
                      income.amount,
                      switch (income.frequency) {
                        IncomeFrequency.daily => l10n.incomeFrequencyDaily,
                        IncomeFrequency.perPatch => l10n.incomeFrequencyPatch,
                        IncomeFrequency.oneTime => l10n.incomeFrequencyOneTime,
                      },
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.editIncome,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            IncomeEditorDialog.show(context, source: income),
                      ),
                      IconButton(
                        tooltip: l10n.deleteIncome,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => execute(
                          () => ref
                              .read(plannerProvider.notifier)
                              .deleteIncomeSource(income.id),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: l10n.addIncome,
          icon: const Icon(Icons.add),
          onPressed: ref.watch(activeAccountProvider) == null
              ? null
              : () => IncomeEditorDialog.show(context),
        ),
      ],
    );
  }
}
