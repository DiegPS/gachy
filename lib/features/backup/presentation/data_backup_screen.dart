import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/components/app_text_field.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_toast.dart';
import '../providers/backup_provider.dart';
import '../../import/presentation/file_import_flows.dart';
import 'widgets/database_status_card.dart';
import 'widgets/local_snapshots_section.dart';
import 'widgets/uigf_transfer_section.dart';
import '../../accounts/providers/account_provider.dart';
import '../../../l10n/generated/app_localizations.dart';

class DataBackupScreen extends ConsumerWidget {
  const DataBackupScreen({super.key});

  static final _uigfStandardUri = Uri.parse(
    'https://uigf.org/en/standards/uigf.html',
  );

  Future<void> _openUigfStandard(BuildContext context) async {
    final opened = await launchUrl(
      _uigfStandardUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      AppToast.show(
        context,
        message: AppLocalizations.of(context).couldNotOpenUigfStandard,
        type: AppToastType.error,
      );
    }
  }

  void _showCreateSnapshotDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    AppDialog.show(
      context: context,
      title: l10n.createManualSnapshot,
      subtitle: l10n.createManualSnapshotSubtitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: l10n.snapshotDescription,
            hintText: l10n.snapshotDescriptionHint,
            controller: controller,
            autofocus: true,
          ),
          const SizedBox(height: AppSpacing.spacing20),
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
                label: l10n.createSnapshot,
                variant: AppButtonVariant.primary,
                onPressed: () async {
                  try {
                    await ref
                        .read(backupProvider.notifier)
                        .createManualSnapshot(controller.text.trim());
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    AppToast.show(
                      context,
                      message: l10n.snapshotCreatedVerified,
                      type: AppToastType.success,
                    );
                  } catch (error) {
                    if (!context.mounted) return;
                    AppToast.show(
                      context,
                      message: l10n.snapshotFailed(error.toString()),
                      type: AppToastType.error,
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exportUigf(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final accounts = ref.read(accountListProvider);
      final service = ref.read(uigfTransferServiceProvider);
      if (accounts.isEmpty || service == null) {
        throw StateError(l10n.noAccountAvailableToExport);
      }
      final summary = await service.exportAccountsToUigf(
        accountIds: accounts.map((account) => account.internalId).toList(),
      );
      final date = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      final path = await ref
          .read(localFileTransferServiceProvider)
          .saveJson(
            suggestedName: 'gachy-uigf-$date.json',
            contents: summary.jsonString,
          );
      if (path == null || !context.mounted) return;
      AppToast.show(
        context,
        message: l10n.uigfExported(path, summary.totalWishes),
        type: AppToastType.success,
      );
    } catch (error) {
      if (context.mounted) {
        AppToast.show(
          context,
          message: l10n.uigfExportFailed(error.toString()),
          type: AppToastType.error,
        );
      }
    }
  }

  Future<void> _exportFullArchive(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final json = await ref.read(backupRepositoryProvider).exportBackupJson();
      final date = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      final path = await ref
          .read(localFileTransferServiceProvider)
          .saveJson(
            suggestedName: 'gachy-full-backup-$date.json',
            contents: json,
          );
      if (path == null || !context.mounted) return;
      AppToast.show(
        context,
        message: l10n.fullArchiveExported(path),
        type: AppToastType.success,
      );
    } catch (error) {
      if (context.mounted) {
        AppToast.show(
          context,
          message: l10n.archiveExportFailed(error.toString()),
          type: AppToastType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(backupProvider);
    final notifier = ref.read(backupProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            title: l10n.backupManagement,
            subtitle: l10n.backupManagementSubtitle,
          ),

          // Real SQLite Database Status (Section 41)
          const DatabaseStatusCard(),

          const SizedBox(height: AppSpacing.spacing24),

          // Local Snapshots
          LocalSnapshotsSection(
            snapshots: state.snapshots,
            onCreateSnapshot: () => _showCreateSnapshotDialog(context, ref),
            onRestoreSnapshot: (id) async {
              await notifier.restoreSnapshot(id);
              refreshImportedDatabaseState(ref);
              if (context.mounted) {
                AppToast.show(
                  context,
                  message: l10n.snapshotRestored,
                  type: AppToastType.success,
                );
              }
            },
            onDeleteSnapshot: (id) async {
              try {
                await notifier.deleteSnapshot(id);
                if (context.mounted) {
                  AppToast.show(
                    context,
                    message: l10n.snapshotRemoved,
                    type: AppToastType.info,
                  );
                }
              } catch (error) {
                if (context.mounted) {
                  AppToast.show(
                    context,
                    message: l10n.snapshotRemoveFailed(error.toString()),
                    type: AppToastType.error,
                  );
                }
              }
            },
          ),

          const SizedBox(height: AppSpacing.spacing24),

          // UIGF 4.2 & Backup Export/Import
          UigfTransferSection(
            onImportUigf: () => showUigfImportFlow(context, ref),
            onExportUigf: () => _exportUigf(context, ref),
            onOpenUigfStandard: () => _openUigfStandard(context),
            onExportAppBackup: () => _exportFullArchive(context, ref),
            onImportAppBackup: () => showFullArchiveRestoreFlow(context, ref),
          ),
        ],
      ),
    );
  }
}
