import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/components/app_toast.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../accounts/providers/account_provider.dart';
import '../../backup/providers/backup_provider.dart';
import '../../backup/presentation/widgets/import_preview_dialog.dart';
import '../../settings/providers/settings_provider.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../providers/import_execution_gate.dart';

void refreshImportedDatabaseState(WidgetRef ref) {
  ref.invalidate(accountListProvider);
  ref.invalidate(activeAccountProvider);
  ref.invalidate(allWishesForAccountProvider);
  ref.invalidate(wishHistoryProvider);
  ref.invalidate(settingsProvider);
  ref.invalidate(backupProvider);
}

Future<void> showUigfImportFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  if (ref.read(importExecutionGateProvider).isRunning) {
    AppToast.show(
      context,
      message: l10n.globalImportAlreadyRunning,
      type: AppToastType.info,
    );
    return;
  }
  try {
    final file = await ref
        .read(localFileTransferServiceProvider)
        .pickJsonFile();
    if (file == null || !context.mounted) return;

    final service = ref.read(uigfTransferServiceProvider);
    if (service == null) {
      throw StateError(l10n.localDatabaseUnavailable);
    }

    final inspection = service.inspectUigfFile(file.contents);
    if (!inspection.validation.isValid || inspection.document == null) {
      final details = inspection.validation.issues
          .where((issue) => issue.severity.name == 'fatal')
          .map((issue) => l10n.uigfValidationIssue(issue.code, issue.path))
          .take(3)
          .join(' · ');
      throw FormatException(
        details.isEmpty ? l10n.invalidUigfDocument : details,
      );
    }

    final preview = await service.previewUigfImport(inspection.document!);
    if (!context.mounted) return;

    await ImportPreviewDialog.show(
      context: context,
      filename: file.name,
      accountUids: preview.accountUids,
      totalRecords: preview.totalWishes,
      newRecords: preview.newWishes,
      duplicateRecords: preview.duplicateWishes,
      conflictRecords: preview.conflictWishes,
      onConfirmImport: (selectedUids) async {
        try {
          final result = await ref
              .read(importExecutionGateProvider.notifier)
              .run(
                owner: 'UIGF',
                operation: () => service.commitUigfImport(
                  document: preview.document,
                  selectedUids: selectedUids.toList(growable: false),
                ),
              );
          if (!result.isSuccess) {
            throw StateError(result.errorMessage ?? l10n.importOperationFailed);
          }
          refreshImportedDatabaseState(ref);
          if (!context.mounted) return false;
          AppToast.show(
            context,
            message: result.backupWarning == null
                ? l10n.uigfImportSummary(
                    result.wishesInserted,
                    result.duplicateWishes,
                    result.conflictWishes,
                  )
                : '${l10n.uigfImportSummary(result.wishesInserted, result.duplicateWishes, result.conflictWishes)} · ${l10n.backupPendingMessage}',
            type: result.conflictWishes > 0 || result.backupWarning != null
                ? AppToastType.warning
                : AppToastType.success,
          );
          return true;
        } catch (error) {
          if (context.mounted) {
            AppToast.show(
              context,
              message: l10n.uigfImportFailed(error.toString()),
              type: AppToastType.error,
            );
          }
          return false;
        }
      },
    );
  } catch (error) {
    if (context.mounted) {
      AppToast.show(
        context,
        message: l10n.couldNotImportUigf(error.toString()),
        type: AppToastType.error,
      );
    }
  }
}

Future<void> showFullArchiveRestoreFlow(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  if (ref.read(importExecutionGateProvider).isRunning) {
    AppToast.show(
      context,
      message: l10n.globalImportAlreadyRunning,
      type: AppToastType.info,
    );
    return;
  }
  try {
    final file = await ref
        .read(localFileTransferServiceProvider)
        .pickJsonFile();
    if (file == null || !context.mounted) return;

    await AppDialog.show(
      context: context,
      title: l10n.restoreFullArchive,
      subtitle: l10n.fullRestoreReplacesData,
      barrierDismissible: false,
      showCloseButton: false,
      content: _FullArchiveRestoreConfirmation(
        filename: file.name,
        onRestore: () async {
          try {
            final ok = await ref
                .read(importExecutionGateProvider.notifier)
                .run(
                  owner: 'full archive restore',
                  operation: () => ref
                      .read(backupRepositoryProvider)
                      .importBackupJson(file.contents),
                );
            if (!ok) {
              throw FormatException(l10n.invalidArchive);
            }
            refreshImportedDatabaseState(ref);
            if (!context.mounted) return false;
            AppToast.show(
              context,
              message: l10n.fullArchiveRestored,
              type: AppToastType.success,
            );
            return true;
          } catch (error) {
            if (context.mounted) {
              AppToast.show(
                context,
                message: l10n.archiveRestoreFailed(error.toString()),
                type: AppToastType.error,
              );
            }
            return false;
          }
        },
      ),
    );
  } catch (error) {
    if (context.mounted) {
      AppToast.show(
        context,
        message: l10n.archiveRestoreFailed(error.toString()),
        type: AppToastType.error,
      );
    }
  }
}

class _FullArchiveRestoreConfirmation extends StatefulWidget {
  final String filename;
  final Future<bool> Function() onRestore;

  const _FullArchiveRestoreConfirmation({
    required this.filename,
    required this.onRestore,
  });

  @override
  State<_FullArchiveRestoreConfirmation> createState() =>
      _FullArchiveRestoreConfirmationState();
}

class _FullArchiveRestoreConfirmationState
    extends State<_FullArchiveRestoreConfirmation> {
  bool _isRestoring = false;

  Future<void> _restore() async {
    if (_isRestoring) return;
    setState(() => _isRestoring = true);
    final restored = await widget.onRestore();
    if (!mounted) return;
    if (restored) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isRestoring = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing12),
          decoration: BoxDecoration(
            color: context.appColors.warning.withOpacity(0.08),
            borderRadius: AppRadius.border8,
            border: Border.all(
              color: context.appColors.warning.withOpacity(0.30),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: context.appColors.warning,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.spacing10),
              Expanded(
                child: Text(
                  l10n.restoreSafetyExplanation(widget.filename),
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.spacing20),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.spacing8,
          runSpacing: AppSpacing.spacing8,
          children: [
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.ghost,
              onPressed: _isRestoring
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
            AppButton(
              label: _isRestoring ? l10n.restoringArchive : l10n.restoreArchive,
              variant: AppButtonVariant.danger,
              isLoading: _isRestoring,
              onPressed: _restore,
            ),
          ],
        ),
      ],
    );
  }
}
