import 'package:flutter/material.dart';

import '../../domain/models/account.dart';
import '../tokens/app_tokens.dart';
import '../components/app_navigation_item.dart';
import '../components/app_icon_button.dart';
import '../../l10n/generated/app_localizations.dart';

enum SidebarDestination {
  overview,
  wishes,
  planner,
  statistics,
  backup,
  settings;

  String localizedLabel(AppLocalizations l10n) => switch (this) {
    SidebarDestination.overview => l10n.overview,
    SidebarDestination.wishes => l10n.wishHistory,
    SidebarDestination.planner => l10n.pullPlanner,
    SidebarDestination.statistics => l10n.statistics,
    SidebarDestination.backup => l10n.dataAndBackup,
    SidebarDestination.settings => l10n.settings,
  };

  IconData get icon {
    switch (this) {
      case SidebarDestination.overview:
        return Icons.dashboard_outlined;
      case SidebarDestination.wishes:
        return Icons.history_edu_outlined;
      case SidebarDestination.planner:
        return Icons.event_note_outlined;
      case SidebarDestination.statistics:
        return Icons.insights_outlined;
      case SidebarDestination.backup:
        return Icons.cloud_sync_outlined;
      case SidebarDestination.settings:
        return Icons.settings_outlined;
    }
  }
}

class DesktopSidebar extends StatelessWidget {
  final SidebarDestination currentDestination;
  final ValueChanged<SidebarDestination> onDestinationSelected;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;
  final Account? activeAccount;
  final VoidCallback? onSwitchAccount;
  final bool showPlanner;

  const DesktopSidebar({
    super.key,
    required this.currentDestination,
    required this.onDestinationSelected,
    required this.isCollapsed,
    required this.onToggleCollapse,
    this.activeAccount,
    this.onSwitchAccount,
    this.showPlanner = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedContainer(
      duration: AppDurations.fast,
      width: isCollapsed ? 60 : 220,
      decoration: BoxDecoration(
        color: context.appColors.surface,
        border: Border(
          right: BorderSide(color: context.appColors.borderSubtle, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Active Account Profile (Requirement 10)
          if (activeAccount != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing8,
                vertical: AppSpacing.spacing8,
              ),
              child: isCollapsed
                  ? Tooltip(
                      message: l10n.accountSwitchTooltip(
                        activeAccount!.displayName,
                        activeAccount!.uid,
                        activeAccount!.server,
                      ),
                      excludeFromSemantics: true,
                      child: InkWell(
                        onTap: onSwitchAccount,
                        borderRadius: AppRadius.border8,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.spacing8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceCard,
                            borderRadius: AppRadius.border8,
                            border: Border.all(
                              color: context.appColors.borderSubtle,
                            ),
                          ),
                          child: Text(
                            activeAccount!.server.substring(0, 2).toUpperCase(),
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.goldAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
                  : InkWell(
                      onTap: onSwitchAccount,
                      borderRadius: AppRadius.border8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spacing10,
                          vertical: AppSpacing.spacing8,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.surfaceCard,
                          borderRadius: AppRadius.border8,
                          border: Border.all(
                            color: context.appColors.borderSubtle,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColors.goldAccentGlow,
                                borderRadius: AppRadius.border4,
                              ),
                              child: Text(
                                activeAccount!.server
                                    .substring(0, 2)
                                    .toUpperCase(),
                                style: AppTypography.labelSmall.copyWith(
                                  color: context.appColors.goldAccent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.spacing8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeAccount!.displayName,
                                    style: AppTypography.labelMedium.copyWith(
                                      color: context.appColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'UID: ${activeAccount!.uid}',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: context.appColors.textMuted,
                                      fontSize: 10,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.swap_horiz,
                              size: 14,
                              color: context.appColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            Divider(height: 1, color: context.appColors.borderSubtle),
            const SizedBox(height: AppSpacing.spacing4),
          ],

          // Top Navigation Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final dest in [
                  SidebarDestination.overview,
                  SidebarDestination.wishes,
                  if (showPlanner) SidebarDestination.planner,
                  SidebarDestination.statistics,
                  SidebarDestination.backup,
                ])
                  AppNavigationItem(
                    icon: dest.icon,
                    label: dest.localizedLabel(l10n),
                    isSelected: currentDestination == dest,
                    isCollapsed: isCollapsed,
                    onTap: () => onDestinationSelected(dest),
                  ),
              ],
            ),
          ),

          Divider(height: 1, color: context.appColors.borderSubtle),
          const SizedBox(height: AppSpacing.spacing4),

          // Bottom Navigation Items (Settings & Collapse toggle)
          AppNavigationItem(
            icon: SidebarDestination.settings.icon,
            label: SidebarDestination.settings.localizedLabel(l10n),
            isSelected: currentDestination == SidebarDestination.settings,
            isCollapsed: isCollapsed,
            onTap: () => onDestinationSelected(SidebarDestination.settings),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing8,
              vertical: AppSpacing.spacing4,
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.end,
              children: [
                AppIconButton(
                  icon: Icon(
                    isCollapsed
                        ? Icons.keyboard_double_arrow_right
                        : Icons.keyboard_double_arrow_left,
                  ),
                  size: 28,
                  tooltip: isCollapsed
                      ? l10n.expandSidebar
                      : l10n.collapseSidebar,
                  onPressed: onToggleCollapse,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.spacing6),
        ],
      ),
    );
  }
}
