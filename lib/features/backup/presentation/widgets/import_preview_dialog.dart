import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_badge.dart';

class ImportPreviewDialog extends StatefulWidget {
  final String filename;
  final List<String> accountUids;
  final int totalRecords;
  final int newRecords;
  final int duplicateRecords;
  final int conflictRecords;
  final Future<bool> Function(Set<String> selectedUids) onConfirmImport;

  const ImportPreviewDialog({
    super.key,
    required this.filename,
    required this.accountUids,
    required this.totalRecords,
    required this.newRecords,
    required this.duplicateRecords,
    required this.conflictRecords,
    required this.onConfirmImport,
  });

  static Future<void> show({
    required BuildContext context,
    required String filename,
    required List<String> accountUids,
    required int totalRecords,
    required int newRecords,
    required int duplicateRecords,
    required int conflictRecords,
    required Future<bool> Function(Set<String> selectedUids) onConfirmImport,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: l10n.uigfImportPreview,
      subtitle: l10n.reviewIncomingWishes,
      barrierDismissible: false,
      showCloseButton: false,
      content: ImportPreviewDialog(
        filename: filename,
        accountUids: accountUids,
        totalRecords: totalRecords,
        newRecords: newRecords,
        duplicateRecords: duplicateRecords,
        conflictRecords: conflictRecords,
        onConfirmImport: onConfirmImport,
      ),
    );
  }

  @override
  State<ImportPreviewDialog> createState() => _ImportPreviewDialogState();
}

class _ImportPreviewDialogState extends State<ImportPreviewDialog> {
  bool _isImporting = false;
  late final Set<String> _selectedUids;

  @override
  void initState() {
    super.initState();
    _selectedUids = widget.accountUids.toSet();
  }

  Future<void> _confirmImport() async {
    if (_isImporting || widget.newRecords == 0 || _selectedUids.isEmpty) return;
    setState(() => _isImporting = true);
    final imported = await widget.onConfirmImport(
      Set.unmodifiable(_selectedUids),
    );
    if (!mounted) return;
    if (imported) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isImporting = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // File and Account metadata
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing12),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border8,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.insert_drive_file_outlined,
                    size: 16,
                    color: context.appColors.goldAccent,
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  Expanded(
                    child: Text(
                      widget.filename,
                      style: AppTypography.labelLarge.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const AppBadge(
                    label: 'UIGF v4.2',
                    variant: AppBadgeVariant.gold,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing6),
              Text(
                widget.accountUids.length == 1
                    ? l10n.accountInFile(widget.accountUids.single)
                    : l10n.accountsFoundChoose(widget.accountUids.length),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              if (widget.accountUids.length > 1) ...[
                const SizedBox(height: AppSpacing.spacing8),
                Wrap(
                  spacing: AppSpacing.spacing8,
                  runSpacing: AppSpacing.spacing6,
                  children: [
                    for (final uid in widget.accountUids)
                      FilterChip(
                        label: Text('UID $uid'),
                        selected: _selectedUids.contains(uid),
                        onSelected: _isImporting
                            ? null
                            : (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedUids.add(uid);
                                  } else {
                                    _selectedUids.remove(uid);
                                  }
                                });
                              },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing16),

        // Record analysis breakdown
        _StatBreakdownRow(
          label: l10n.totalRecordsInFile,
          value: '${widget.totalRecords}',
          color: context.appColors.textPrimary,
        ),
        Divider(height: 12, color: context.appColors.borderSubtle),
        _StatBreakdownRow(
          label: l10n.newWishesToImport,
          value: '+${widget.newRecords}',
          color: context.appColors.success,
          isBold: true,
        ),
        Divider(height: 12, color: context.appColors.borderSubtle),
        _StatBreakdownRow(
          label: l10n.duplicatesInDatabase,
          value: '${widget.duplicateRecords}',
          color: context.appColors.textMuted,
        ),
        Divider(height: 12, color: context.appColors.borderSubtle),
        _StatBreakdownRow(
          label: l10n.potentialConflicts,
          value: '${widget.conflictRecords}',
          color: widget.conflictRecords > 0
              ? context.appColors.warning
              : context.appColors.textMuted,
        ),

        const SizedBox(height: AppSpacing.spacing24),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.ghost,
              onPressed: _isImporting
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: AppSpacing.spacing8),
            AppButton(
              label: widget.newRecords == 0
                  ? l10n.nothingNewToImport
                  : _selectedUids.isEmpty
                  ? l10n.selectAnAccount
                  : widget.accountUids.length == 1
                  ? l10n.mergeWishes(widget.newRecords)
                  : l10n.mergeSelectedAccounts,
              variant: AppButtonVariant.primary,
              isLoading: _isImporting,
              onPressed: widget.newRecords == 0 || _selectedUids.isEmpty
                  ? null
                  : _confirmImport,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatBreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isBold;

  const _StatBreakdownRow({
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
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
        Text(
          value,
          style: AppTypography.numberTable.copyWith(
            color: color,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
