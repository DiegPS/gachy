import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock_provider.dart';
import '../../../../data/reference/banner_entry.dart';
import '../../../../domain/models/planner_target.dart';
import '../../../../domain/models/wish.dart';
import '../../../../domain/services/planner_configuration.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_date_time_field.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_text_field.dart';
import '../../../accounts/providers/account_provider.dart';
import '../../providers/planner_provider.dart';
import '../planner_localization.dart';

class TargetEditorDialog extends ConsumerStatefulWidget {
  final PlannerTarget? target;
  const TargetEditorDialog({super.key, this.target});

  static Future<void> show(BuildContext context, {PlannerTarget? target}) =>
      AppDialog.show(
        context: context,
        title: target == null
            ? AppLocalizations.of(context).addPlannerTarget
            : AppLocalizations.of(context).editTarget,
        content: TargetEditorDialog(target: target),
        maxWidth: 620,
      );

  @override
  ConsumerState<TargetEditorDialog> createState() => _TargetEditorDialogState();
}

class _TargetEditorDialogState extends ConsumerState<TargetEditorDialog> {
  late PlannerTarget _draft;
  late TextEditingController _name;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)().toUtc();
    _draft =
        widget.target ??
        PlannerTarget(
          id: 'target_${now.microsecondsSinceEpoch}',
          accountId: ref.read(activeAccountIdProvider),
          name: '',
          itemType: WishItemType.character,
          priority: TargetPriority.hardLock,
          availableFrom: now,
          deadline: now.add(const Duration(days: 21)),
          dateSource: TargetDateSource.manual,
        );
    _name = TextEditingController(text: _draft.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _selectBanner(BannerEntry banner, String itemId, String name) {
    final account = ref.read(activeAccountProvider);
    setState(() {
      _name.text = name;
      _draft = _draft.copyWith(
        name: name,
        canonicalItemId: itemId,
        bannerInstanceId: banner.id,
        dateSource: TargetDateSource.officialBanner,
        availableFrom: banner.getStartUtc(
          server: account?.server,
          uid: account?.uid,
        ),
        deadline: banner.getEndUtc(server: account?.server, uid: account?.uid),
      );
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final notifier = ref.read(plannerProvider.notifier);
      if (widget.target == null) {
        await notifier.addTarget(_draft);
      } else {
        await notifier.updateTarget(_draft);
      }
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
    final now = ref.watch(currentTimeProvider);
    final account = ref.watch(activeAccountProvider);
    final catalog = ref.watch(plannerBannerCatalogProvider);
    final banners = (catalog.value ?? const <BannerEntry>[])
        .where(
          (b) =>
              (_draft.itemType == WishItemType.weapon
                  ? b.gachaType == '302'
                  : b.gachaType == '301' || b.gachaType == '400') &&
              !b
                  .getEndUtc(server: account?.server, uid: account?.uid)
                  .isBefore(now),
        )
        .toList();
    final official = _draft.dateSource == TargetDateSource.officialBanner;
    final max = _draft.itemType == WishItemType.character ? 7 : 5;
    final validation = localizedPlannerValidation(
      l10n,
      const PlannerConfiguration().validateTarget(_draft, now),
    );
    final options = <DropdownMenuItem<String>>[];
    final selections = <String, (BannerEntry, String, String)>{};
    for (final b in banners) {
      for (final item in [
        (b.featuredItemId, b.featuredName),
        if (b.secondaryFeaturedItemId != null &&
            b.secondaryFeaturedName != null)
          (b.secondaryFeaturedItemId!, b.secondaryFeaturedName!),
      ]) {
        final key = '${b.id}:${item.$1}';
        selections[key] = (b, item.$1, item.$2);
        options.add(
          DropdownMenuItem(
            value: key,
            child: Text(
              '${item.$2} · ${b.version} / ${b.phase}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      }
    }
    final selectedKey = '${_draft.bannerInstanceId}:${_draft.canonicalItemId}';
    return AbsorbPointer(
      absorbing: _saving,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<WishItemType>(
            initialValue: _draft.itemType,
            decoration: InputDecoration(labelText: l10n.itemType),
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
            onChanged: (type) {
              if (type == null) return;
              setState(() {
                _draft = _draft.copyWith(
                  itemType: type,
                  clearIdentity: true,
                  dateSource: TargetDateSource.manual,
                  currentCopies: 0,
                  desiredCopies: 1,
                );
              });
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<bool>(
            key: ValueKey(official),
            initialValue: official,
            decoration: InputDecoration(labelText: l10n.plannerDateMode),
            items: [
              DropdownMenuItem(
                value: false,
                child: Text(l10n.plannerManualDates),
              ),
              DropdownMenuItem(
                value: true,
                child: Text(l10n.plannerOfficialDates),
              ),
            ],
            onChanged: (value) => setState(
              () => _draft = _draft.copyWith(
                dateSource: value == true
                    ? TargetDateSource.officialBanner
                    : TargetDateSource.manual,
                clearIdentity: value != true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (official) ...[
            if (catalog.isLoading) const LinearProgressIndicator(),
            if (options.isEmpty) Text(l10n.plannerBannerUnavailable),
            DropdownButtonFormField<String>(
              key: ValueKey(selectedKey),
              initialValue: selections.containsKey(selectedKey)
                  ? selectedKey
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.plannerBannerSelection,
              ),
              items: options,
              onChanged: (key) {
                final selection = selections[key];
                if (selection != null) {
                  _selectBanner(selection.$1, selection.$2, selection.$3);
                }
              },
            ),
            if (catalog.hasError)
              AppButton(
                label: l10n.retry,
                variant: AppButtonVariant.ghost,
                onPressed: () => ref.invalidate(plannerBannerCatalogProvider),
              ),
          ] else ...[
            AppTextField(
              label: l10n.targetName,
              controller: _name,
              onChanged: (name) =>
                  setState(() => _draft = _draft.copyWith(name: name.trim())),
            ),
            const SizedBox(height: 8),
            Text(l10n.plannerManualIdentityNotice),
          ],
          AppDateTimeField(
            label: l10n.plannerStartDate,
            value: _draft.availableFrom,
            onChanged: official
                ? null
                : (date) => setState(
                    () => _draft = _draft.copyWith(availableFrom: date),
                  ),
          ),
          AppDateTimeField(
            label: l10n.plannerEndDate,
            value: _draft.deadline,
            onChanged: official
                ? null
                : (date) =>
                      setState(() => _draft = _draft.copyWith(deadline: date)),
          ),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('current_${_draft.itemType}'),
                  initialValue: _draft.currentCopies,
                  decoration: InputDecoration(labelText: l10n.currentOwnership),
                  items: [
                    for (var i = 0; i <= max; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(_copyLabel(i, l10n)),
                      ),
                  ],
                  onChanged: (i) => setState(
                    () => _draft = _draft.copyWith(currentCopies: i),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('desired_${_draft.itemType}'),
                  initialValue: _draft.desiredCopies,
                  decoration: InputDecoration(labelText: l10n.targetGoal),
                  items: [
                    for (var i = 1; i <= max; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(_copyLabel(i, l10n)),
                      ),
                  ],
                  onChanged: (i) => setState(
                    () => _draft = _draft.copyWith(desiredCopies: i),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TargetPriority>(
            initialValue: _draft.priority,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.priorityStrategy),
            items: [
              for (final p in TargetPriority.values)
                DropdownMenuItem(
                  value: p,
                  child: Text(switch (p) {
                    TargetPriority.hardLock => l10n.priorityHardLock,
                    TargetPriority.optional => l10n.priorityOptional,
                    TargetPriority.oneShot => l10n.priorityOneShot,
                  }),
                ),
            ],
            onChanged: (p) =>
                setState(() => _draft = _draft.copyWith(priority: p)),
          ),
          const SizedBox(height: 12),
          if (validation != null || _error != null)
            Text(
              _error ?? validation!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          AppButton(
            label: _saving ? l10n.updating : l10n.saveTarget,
            onPressed:
                validation == null &&
                    account?.internalId == _draft.accountId &&
                    !_saving
                ? _save
                : null,
          ),
        ],
      ),
    );
  }

  String _copyLabel(int copies, AppLocalizations l10n) => copies == 0
      ? l10n.unowned
      : _draft.itemType == WishItemType.character
      ? 'C${copies - 1}'
      : 'R$copies';
}
