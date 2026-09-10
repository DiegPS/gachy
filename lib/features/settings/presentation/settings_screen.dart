import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/app_settings.dart';
import '../../../core/constants/brand_strings.dart';
import '../../../core/paths/app_paths.dart';
import '../../../data/database/database_provider.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../ui/components/app_card.dart';
import '../../../ui/components/app_badge.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_toast.dart';
import '../../../ui/components/app_segmented_control.dart';
import '../../backup/providers/backup_provider.dart';
import '../providers/settings_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../data/metadata/visual_metadata_service.dart';
import '../../../core/formatting/app_date_time_formatter.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final dbPathAsync = ref.watch(databasePathProvider);
    final storageBytesAsync = ref.watch(storageFootprintProvider);
    final l10n = AppLocalizations.of(context);
    final visualIndex = ref.watch(visualIndexRefreshProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            title: l10n.applicationSettings,
            subtitle: l10n.settingsSubtitle,
          ),

          // 1. General (§70: General: Language, Startup options, window close behavior)
          _SettingsGroup(
            title: '1. ${l10n.general}',
            children: [
              _SettingsTile(
                title: l10n.language,
                subtitle: l10n.languageSubtitle,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing12,
                  ),
                  decoration: BoxDecoration(
                    color: context.appColors.surfaceCard,
                    borderRadius: AppRadius.border8,
                    border: Border.all(color: context.appColors.borderCard),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<AppLanguage>(
                      value: settings.language,
                      dropdownColor: context.appColors.surfaceOverlay,
                      items: AppLanguage.values.map((l) {
                        return DropdownMenuItem(
                          value: l,
                          child: Text(
                            l == AppLanguage.english
                                ? l10n.englishLanguage
                                : l10n.spanishLanguage,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) notifier.setLanguage(val);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // 2. Appearance (§70: Appearance: Theme, scale/density, sidebar collapsed)
          _SettingsGroup(
            title: '2. ${l10n.appearance}',
            children: [
              _SettingsTile(
                title: l10n.interfaceTheme,
                subtitle: l10n.interfaceThemeSubtitle,
                trailing: AppSegmentedControl<AppThemePreference>(
                  selectedValue: settings.themePreference,
                  items: [
                    SegmentItem(
                      value: AppThemePreference.system,
                      label: l10n.system,
                      icon: Icon(Icons.desktop_windows_outlined),
                    ),
                    SegmentItem(
                      value: AppThemePreference.dark,
                      label: l10n.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                    SegmentItem(
                      value: AppThemePreference.light,
                      label: l10n.light,
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                  ],
                  onValueChanged: notifier.setThemePreference,
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.snapshotRetention,
                subtitle: l10n.snapshotRetentionSubtitle,
                trailing: DropdownButton<int>(
                  value: settings.maxAutomaticSnapshots,
                  dropdownColor: context.appColors.surfaceOverlay,
                  items:
                      ({
                            0,
                            5,
                            10,
                            20,
                            50,
                            settings.maxAutomaticSnapshots,
                          }.toList()..sort())
                          .map(
                            (count) => DropdownMenuItem(
                              value: count,
                              child: Text(
                                count == 0
                                    ? l10n.unlimitedSnapshots
                                    : l10n.copiesRetained(count),
                              ),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) notifier.setMaxSnapshots(value);
                  },
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.compactSidebar,
                subtitle: l10n.compactSidebarSubtitle,
                trailing: Switch(
                  value: settings.collapseSidebar,
                  activeColor: context.appColors.goldAccent,
                  onChanged: (_) => notifier.toggleSidebar(),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // 3. Data (§70: Data: Active database size, purge options, storage location)
          _SettingsGroup(
            title: '3. ${l10n.dataStorage}',
            children: [
              _SettingsTile(
                title: l10n.databaseLocation,
                subtitle:
                    dbPathAsync.value ??
                    r'%LOCALAPPDATA%\Wishi\wish_tracker.db',
                trailing: AppButton(
                  label: l10n.openDirectory,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    final dbFile = await AppPaths.databaseFile;
                    if (Platform.isWindows) {
                      Process.run('explorer.exe', ['/select,', dbFile.path]);
                    }
                    if (context.mounted) {
                      AppToast.show(
                        context,
                        message: l10n.databaseDirectoryMessage(
                          dbFile.parent.path,
                        ),
                        type: AppToastType.info,
                      );
                    }
                  },
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.storageFootprint,
                subtitle: l10n.storageFootprintDescription,
                trailing: Text(
                  storageBytesAsync.when(
                    data: (bytes) => formatStorageSize(bytes),
                    loading: () => l10n.calculating,
                    error: (_, _) => l10n.unknown,
                  ),
                  style: AppTypography.labelLarge.copyWith(
                    color: context.appColors.goldAccentLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.purgeTemporaryCache,
                subtitle: l10n.purgeTemporaryCacheDescription,
                trailing: AppButton(
                  label: l10n.purgeCache,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.ghost,
                  onPressed: () async {
                    await ref
                        .read(visualMetadataServiceProvider)
                        .clearAssetCache();
                    if (context.mounted) {
                      AppToast.show(
                        context,
                        message: l10n.imageCacheRemoved,
                        type: AppToastType.success,
                      );
                    }
                  },
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.visualAssetIndex,
                subtitle:
                    visualIndex.errorMessage ??
                    (visualIndex.lastSuccessfulRefresh == null
                        ? l10n.visualIndexWaiting
                        : l10n.visualIndexUpdated(
                            visualIndex.entryCount,
                            AppDateTimeFormatter.of(
                              context,
                            ).localDateTime(visualIndex.lastSuccessfulRefresh!),
                          )),
                trailing: AppButton(
                  label:
                      visualIndex.status == VisualIndexRefreshStatus.refreshing
                      ? l10n.updating
                      : l10n.updateNow,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed:
                      visualIndex.status == VisualIndexRefreshStatus.refreshing
                      ? null
                      : () => ref
                            .read(visualIndexRefreshProvider.notifier)
                            .refresh(force: true),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // 5. Backup (§70: Backup: Automatic snapshots, snapshot frequency, retention cap, manual trigger)
          _SettingsGroup(
            title: '4. ${l10n.backupPolicies}',
            children: [
              _SettingsTile(
                title: l10n.automaticSnapshots,
                subtitle: l10n.automaticSnapshotsSubtitle,
                trailing: Switch(
                  value: settings.isAutoBackupEnabled,
                  activeColor: context.appColors.goldAccent,
                  onChanged: notifier.setAutoBackup,
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.manualSnapshotTrigger,
                subtitle: l10n.manualSnapshotTriggerDescription,
                trailing: AppButton(
                  label: l10n.snapshotNow,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.primary,
                  onPressed: () async {
                    try {
                      await ref
                          .read(backupProvider.notifier)
                          .createManualSnapshot(l10n.settingsSnapshotNote);
                      ref.invalidate(storageFootprintProvider);
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.manualSnapshotCreated,
                          type: AppToastType.success,
                        );
                      }
                    } catch (error) {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.snapshotFailed(error.toString()),
                          type: AppToastType.error,
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // 6. Advanced (§70: Advanced: SQLite integrity check, vacuum/defrag database, verbose logging toggle)
          _SettingsGroup(
            title: '5. ${l10n.advanced}',
            children: [
              _SettingsTile(
                title: l10n.sqliteIntegrityCheck,
                subtitle: l10n.sqliteIntegrityDescription,
                trailing: AppButton(
                  label: l10n.verifyIntegrity,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    final db = ref.read(appDatabaseProvider);
                    if (db == null) {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.databaseNotAvailable,
                          type: AppToastType.error,
                        );
                      }
                      return;
                    }
                    try {
                      final status = await db.verifyIntegrity();
                      if (status.toLowerCase() != 'ok') {
                        throw StateError(
                          l10n.integrityUnexpectedStatus(status),
                        );
                      }
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.databaseIntegrityVerified(status),
                          type: AppToastType.success,
                        );
                      }
                    } catch (error) {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.integrityCheckFailed(error.toString()),
                          type: AppToastType.error,
                        );
                      }
                    }
                  },
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.vacuumDatabaseTitle,
                subtitle: l10n.vacuumDatabaseDescription,
                trailing: AppButton(
                  label: l10n.vacuumDatabase,
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    final db = ref.read(appDatabaseProvider);
                    if (db == null) {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.databaseNotAvailable,
                          type: AppToastType.error,
                        );
                      }
                      return;
                    }
                    try {
                      await db.vacuumDatabase();
                      ref.invalidate(storageFootprintProvider);
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.databaseCompacted,
                          type: AppToastType.success,
                        );
                      }
                    } catch (error) {
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          message: l10n.databaseCompactionFailed(
                            error.toString(),
                          ),
                          type: AppToastType.error,
                        );
                      }
                    }
                  },
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.radianceCalculations,
                subtitle: l10n.radianceCalculationsDescription,
                trailing: Switch(
                  value: settings.showRadiancePredictions,
                  activeColor: context.appColors.goldAccent,
                  onChanged: (val) => notifier.setShowRadiance(val),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // 7. About (§70: About: App name, version, license, local-first privacy manifest)
          _SettingsGroup(
            title: '6. ${l10n.about}',
            children: [
              _SettingsTile(
                title: BrandStrings.appName,
                subtitle: l10n.appVersionLabel(
                  l10n.genshinDesktopCompanion,
                  BrandStrings.appVersion,
                ),
                trailing: AppBadge(
                  label: l10n.desktopPackage,
                  variant: AppBadgeVariant.neutral,
                ),
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _SettingsTile(
                title: l10n.licenseAndOpenSource,
                subtitle: l10n.licenseDescription,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: BrandStrings.appName,
                  applicationVersion: BrandStrings.appVersion,
                  applicationLegalese: l10n.licenseLegalese,
                ),
                trailing: AppBadge(
                  label: l10n.mitLicense,
                  variant: AppBadgeVariant.gold,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacing20),

          // Privacy Card
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.spacing20),
            borderColor: context.appColors.goldAccent.withOpacity(0.3),
            backgroundColor: context.appColors.goldAccentGlow.withOpacity(0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: context.appColors.goldAccent,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.spacing12),
                    Text(
                      l10n.localFirstPrivacy,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.goldAccentLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.spacing8),
                Text(
                  l10n.privacyPromise,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing8),
                Text(
                  l10n.privacyArchitecture,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsGroup({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            color: context.appColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing8),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelLarge.copyWith(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing2),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.spacing16),
          trailing,
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}
