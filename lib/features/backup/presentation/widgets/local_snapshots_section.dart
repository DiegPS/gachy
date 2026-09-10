import 'package:flutter/material.dart';

import '../../../../domain/models/backup_record.dart';
import '../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_card.dart';
import '../../../../ui/components/app_badge.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_icon_button.dart';

class LocalSnapshotsSection extends StatelessWidget {
  final List<BackupRecord> snapshots;
  final VoidCallback onCreateSnapshot;
  final ValueChanged<String> onRestoreSnapshot;
  final ValueChanged<String> onDeleteSnapshot;

  const LocalSnapshotsSection({
    super.key,
    required this.snapshots,
    required this.onCreateSnapshot,
    required this.onRestoreSnapshot,
    required this.onDeleteSnapshot,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = AppDateTimeFormatter.of(context);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.localSqliteSnapshots,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      l10n.localSnapshotsDescription,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing16),
              AppButton(
                label: l10n.createSnapshot,
                icon: const Icon(Icons.camera_alt_outlined),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: onCreateSnapshot,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),

          for (final snap in snapshots) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.spacing12),
              margin: const EdgeInsets.only(bottom: AppSpacing.spacing8),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: AppRadius.border8,
                border: Border.all(color: context.appColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceCard,
                      borderRadius: AppRadius.border6,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.restore_page_outlined,
                      color: context.appColors.goldAccent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              dateFormat.localDateTime(snap.timestamp),
                              style: AppTypography.labelLarge.copyWith(
                                color: context.appColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.spacing8),
                            AppBadge(
                              label: _backupTypeLabel(l10n, snap.type),
                              variant: snap.type == BackupType.manual
                                  ? AppBadgeVariant.gold
                                  : AppBadgeVariant.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.spacing2),
                        Text(
                          l10n.snapshotSummary(
                            snap.note ?? l10n.automaticSafetyCopy,
                            snap.wishesCount,
                            snap.accountsCount,
                            snap.formattedSize,
                          ),
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppButton(
                    label: l10n.restore,
                    size: AppButtonSize.compact,
                    variant: AppButtonVariant.secondary,
                    onPressed: snap.filePath == null
                        ? null
                        : () => onRestoreSnapshot(snap.id),
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  AppIconButton(
                    icon: const Icon(Icons.delete_outline),
                    size: 28,
                    onPressed: () => onDeleteSnapshot(snap.id),
                    tooltip: l10n.deleteSnapshot,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _backupTypeLabel(AppLocalizations l10n, BackupType type) {
    return switch (type) {
      BackupType.autoSnapshot => l10n.backupTypeAutomatic,
      BackupType.beforeImport => l10n.backupTypeBeforeImport,
      BackupType.afterImport => l10n.backupTypeAfterImport,
      BackupType.beforeRestore => l10n.backupTypeBeforeRestore,
      BackupType.manual => l10n.backupTypeManual,
      BackupType.cloud => l10n.backupTypeCloud,
    };
  }
}
