import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_badge.dart';

class UigfTransferSection extends StatelessWidget {
  final VoidCallback onImportUigf;
  final VoidCallback onImportAppBackup;
  final VoidCallback onExportUigf;
  final VoidCallback onOpenUigfStandard;
  final VoidCallback onExportAppBackup;

  const UigfTransferSection({
    super.key,
    required this.onImportUigf,
    required this.onImportAppBackup,
    required this.onExportUigf,
    required this.onOpenUigfStandard,
    required this.onExportAppBackup,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.spacing8,
                      runSpacing: AppSpacing.spacing6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.standardFormatsAndUigf,
                          style: AppTypography.titleSmall.copyWith(
                            color: context.appColors.textPrimary,
                          ),
                        ),
                        AppBadge(
                          label: l10n.uigfStandard,
                          variant: AppBadgeVariant.gold,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      l10n.uigfTransferDescription,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    TextButton.icon(
                      onPressed: onOpenUigfStandard,
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(l10n.openUigfStandard),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing16),
              Row(
                children: [
                  AppButton(
                    label: l10n.exportUigf,
                    size: AppButtonSize.compact,
                    icon: const Icon(Icons.file_upload_outlined),
                    variant: AppButtonVariant.secondary,
                    onPressed: onExportUigf,
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  AppButton(
                    label: l10n.importUigfFile,
                    size: AppButtonSize.compact,
                    icon: const Icon(Icons.file_download_outlined),
                    variant: AppButtonVariant.primary,
                    onPressed: onImportUigf,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),

          // Secondary Full Backup export button
          Container(
            padding: const EdgeInsets.all(AppSpacing.spacing12),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: AppRadius.border8,
              border: Border.all(color: context.appColors.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.archive_outlined,
                  size: 20,
                  color: context.appColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.wishTrackerFullArchive,
                        style: AppTypography.labelLarge.copyWith(
                          color: context.appColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.fullArchiveContents,
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppButton(
                  label: l10n.exportFullArchive,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed: onExportAppBackup,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppButton(
                  label: l10n.restoreFullArchive,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed: onImportAppBackup,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
