import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/models/resource_state.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_text_field.dart';
import '../../providers/planner_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ResourceEditorDialog extends ConsumerStatefulWidget {
  final ResourceState initialResources;

  const ResourceEditorDialog({super.key, required this.initialResources});

  static Future<void> show(BuildContext context, ResourceState initial) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.updateResourceReserves,
      subtitle: l10n.updateResourceReservesSubtitle,
      content: ResourceEditorDialog(initialResources: initial),
    );
  }

  @override
  ConsumerState<ResourceEditorDialog> createState() =>
      _ResourceEditorDialogState();
}

class _ResourceEditorDialogState extends ConsumerState<ResourceEditorDialog> {
  late final TextEditingController _primosController;
  late final TextEditingController _fatesController;
  late final TextEditingController _starglitterController;
  late final TextEditingController _acquaintController;

  @override
  void initState() {
    super.initState();
    _primosController = TextEditingController(
      text: '${widget.initialResources.primogems}',
    );
    _fatesController = TextEditingController(
      text: '${widget.initialResources.intertwinedFates}',
    );
    _starglitterController = TextEditingController(
      text: '${widget.initialResources.starglitter}',
    );
    _acquaintController = TextEditingController(
      text: '${widget.initialResources.acquaintFates}',
    );
  }

  @override
  void dispose() {
    _primosController.dispose();
    _fatesController.dispose();
    _starglitterController.dispose();
    _acquaintController.dispose();
    super.dispose();
  }

  void _save() {
    final updated = ResourceState(
      primogems: int.tryParse(_primosController.text) ?? 0,
      intertwinedFates: int.tryParse(_fatesController.text) ?? 0,
      starglitter: int.tryParse(_starglitterController.text) ?? 0,
      acquaintFates: int.tryParse(_acquaintController.text) ?? 0,
      genesisCrystals: widget.initialResources.genesisCrystals,
    );

    ref.read(plannerProvider.notifier).updateResources(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.primogemsConversionLabel,
          hintText: 'e.g. 12840',
          controller: _primosController,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.spacing16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.intertwinedFates,
                hintText: 'e.g. 14',
                controller: _fatesController,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: AppSpacing.spacing12),
            Expanded(
              child: AppTextField(
                label: l10n.masterlessStarglitter,
                hintText: 'e.g. 38',
                controller: _starglitterController,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing16),
        AppTextField(
          label: l10n.acquaintFatesStandard,
          hintText: 'e.g. 5',
          controller: _acquaintController,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.spacing24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: AppSpacing.spacing8),
            AppButton(
              label: l10n.saveReserves,
              variant: AppButtonVariant.primary,
              onPressed: _save,
            ),
          ],
        ),
      ],
    );
  }
}
