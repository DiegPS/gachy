import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/services/planner_configuration.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_date_time_field.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_text_field.dart';
import '../../../accounts/providers/account_provider.dart';
import '../../providers/planner_provider.dart';
import '../planner_localization.dart';

class IncomeEditorDialog extends ConsumerStatefulWidget {
  final IncomeSource? source;
  const IncomeEditorDialog({super.key, this.source});
  static Future<void> show(BuildContext context, {IncomeSource? source}) =>
      AppDialog.show(
        context: context,
        title: source == null
            ? AppLocalizations.of(context).addIncome
            : AppLocalizations.of(context).editIncome,
        content: IncomeEditorDialog(source: source),
        maxWidth: 600,
      );
  @override
  ConsumerState<IncomeEditorDialog> createState() => _IncomeEditorDialogState();
}

class _IncomeEditorDialogState extends ConsumerState<IncomeEditorDialog> {
  late IncomeSource _draft;
  late final String _accountId;
  late final TextEditingController _name;
  late final TextEditingController _amount;
  bool _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)().toUtc();
    _accountId = ref.read(activeAccountIdProvider);
    _draft =
        widget.source ??
        IncomeSource(
          id: 'income_${now.microsecondsSinceEpoch}',
          name: '',
          amount: 0,
          frequency: IncomeFrequency.daily,
          startDate: now,
          endDate: now.add(const Duration(days: 30)),
        );
    _name = TextEditingController(text: _draft.name);
    _amount = TextEditingController(text: '${_draft.amount}');
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(plannerProvider.notifier)
          .saveIncomeSource(_accountId, _draft);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = AppLocalizations.of(context).plannerSaveFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validation = localizedPlannerValidation(
      l10n,
      const PlannerConfiguration().validateIncome(_draft),
    );
    return AbsorbPointer(
      absorbing: _saving,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.source == null) ...[
            DropdownButtonFormField<IncomeTemplate>(
              decoration: InputDecoration(labelText: l10n.incomeTemplate),
              items: [
                DropdownMenuItem(
                  value: IncomeTemplate.custom,
                  child: Text(l10n.incomeCustomTemplate),
                ),
                DropdownMenuItem(
                  value: IncomeTemplate.dailyCommissions,
                  child: Text(l10n.incomeDailyTemplate),
                ),
                DropdownMenuItem(
                  value: IncomeTemplate.subscription,
                  child: Text(l10n.incomeSubscriptionTemplate),
                ),
                DropdownMenuItem(
                  value: IncomeTemplate.event,
                  child: Text(l10n.incomeEventTemplate),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  final name = switch (value) {
                    IncomeTemplate.dailyCommissions => l10n.incomeDailyTemplate,
                    IncomeTemplate.subscription =>
                      l10n.incomeSubscriptionTemplate,
                    IncomeTemplate.event => l10n.incomeEventTemplate,
                    _ => '',
                  };
                  final amount = value.suggestedAmount;
                  _name.text = name;
                  _amount.text = '$amount';
                  _draft = _draft.copyWith(
                    name: name,
                    amount: amount,
                    frequency: value.frequency,
                    isEnabled: false,
                    confidence: value.confidence,
                  );
                });
              },
            ),
            const SizedBox(height: 12),
          ],
          AppTextField(
            label: l10n.incomeName,
            controller: _name,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(name: v.trim())),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.incomeAmount,
            controller: _amount,
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(amount: int.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<IncomeFrequency>(
            key: ValueKey(_draft.frequency),
            initialValue: _draft.frequency,
            decoration: InputDecoration(labelText: l10n.incomeFrequency),
            items: [
              for (final frequency in IncomeFrequency.values)
                DropdownMenuItem(
                  value: frequency,
                  child: Text(switch (frequency) {
                    IncomeFrequency.daily => l10n.incomeFrequencyDaily,
                    IncomeFrequency.perPatch => l10n.incomeFrequencyPatch,
                    IncomeFrequency.oneTime => l10n.incomeFrequencyOneTime,
                  }),
                ),
            ],
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(frequency: v)),
          ),
          AppDateTimeField(
            label: l10n.incomeStartDate,
            value: _draft.startDate,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(startDate: v)),
          ),
          if (_draft.frequency != IncomeFrequency.oneTime)
            AppDateTimeField(
              label: l10n.incomeEndDate,
              value: _draft.endDate,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(endDate: v)),
            ),
          Text(l10n.incomeTimingExplanation),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.incomeEnabled),
            value: _draft.isEnabled,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(isEnabled: v)),
          ),
          if (validation != null || _error != null)
            Text(
              _error ?? validation!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          AppButton(
            label: _saving ? l10n.updating : l10n.saveConfiguration,
            onPressed:
                validation == null &&
                    !_saving &&
                    ref.watch(activeAccountIdProvider) == _accountId
                ? _save
                : null,
          ),
        ],
      ),
    );
  }
}
