import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../tokens/app_tokens.dart';
import '../components/app_toast.dart';
import 'title_bar.dart';
import 'sidebar.dart';
import 'command_palette.dart';
import '../../features/overview/presentation/overview_screen.dart';
import '../../features/wishes/presentation/wish_history_screen.dart';
import '../../features/planner/presentation/planner_screen.dart';
import '../../features/statistics/presentation/statistics_screen.dart';
import '../../features/backup/presentation/data_backup_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/providers/settings_provider.dart';
import '../../features/backup/providers/backup_provider.dart';
import '../../features/wishes/providers/wish_history_provider.dart';
import '../../features/accounts/presentation/account_switcher_dialog.dart';
import '../../features/accounts/providers/account_provider.dart';
import '../../features/import/presentation/import_dialog.dart';
import '../../features/import/presentation/import_source_dialog.dart';
import '../../features/games/presentation/game_selection_dialog.dart';
import '../../features/games/providers/game_provider.dart';
import '../../features/import/presentation/file_import_flows.dart';
import '../../features/import/providers/import_state_provider.dart';
import '../../features/import/providers/background_sync_provider.dart';
import '../../features/import/providers/import_execution_gate.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../domain/games/game_id.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  SidebarDestination _currentDestination = SidebarDestination.overview;
  final Set<SidebarDestination> _visitedDestinations = {
    SidebarDestination.overview,
  };
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // Automatic launch sync is only for returning users. A clean installation
    // must keep the first-run onboarding visible even when Genshin's local
    // cache can already be read; the user confirms that first import there.
    unawaited(_startLaunchSyncForPersistedAccount());
    _screens = [
      OverviewScreen(
        onOpenWishes: () => _selectDestination(SidebarDestination.wishes),
        onOpenPlanner: () => _selectDestination(SidebarDestination.planner),
        // There is no active account on first run, so let the user choose the
        // game before attempting to discover its local history.
        onSyncFromGenshin: _openAddAccountDialog,
        onImportUigf: () => showUigfImportFlow(context, ref),
        onAddAccount: _openAddAccountDialog,
      ),
      WishHistoryScreen(
        onOpenImport: _openImportMenu,
        onSyncFromGenshin: _openAutomaticImportDialog,
      ),
      const PlannerScreen(),
      const StatisticsScreen(),
      const DataBackupScreen(),
      const SettingsScreen(),
    ];
  }

  Future<void> _startLaunchSyncForPersistedAccount() async {
    final account = await ref.read(activeAccountBootstrapProvider.future);
    if (!mounted || account == null) return;
    await ref.read(backgroundSyncProvider.notifier).startLaunchSync();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _openCommandPalette() => CommandPaletteDialog.show(context, _commands());

  List<CommandAction> _commands() {
    final l10n = AppLocalizations.of(context);
    final isGenshin =
        ref.read(activeAccountProvider)?.gameId == GameId.genshinImpact;
    return [
      CommandAction(
        title: l10n.importWishes,
        category: l10n.dataImport,
        icon: Icons.download,
        activator: const SingleActivator(
          LogicalKeyboardKey.keyI,
          control: true,
        ),
        onSelect: _openImportMenu,
      ),
      CommandAction(
        title: l10n.switchAccount,
        category: l10n.accounts,
        icon: Icons.switch_account_outlined,
        activator: const SingleActivator(LogicalKeyboardKey.keyA, alt: true),
        onSelect: _showAccountSwitcher,
      ),
      if (isGenshin)
        CommandAction(
          title: l10n.openPlanner,
          category: l10n.navigation,
          icon: Icons.event_note_outlined,
          onSelect: () => _selectDestination(SidebarDestination.planner),
        ),
      CommandAction(
        title: l10n.openHistory,
        category: l10n.navigation,
        icon: Icons.history_edu_outlined,
        onSelect: () => _selectDestination(SidebarDestination.wishes),
      ),
      CommandAction(
        title: l10n.openStatistics,
        category: l10n.navigation,
        icon: Icons.insights_outlined,
        onSelect: () => _selectDestination(SidebarDestination.statistics),
      ),
      CommandAction(
        title: l10n.openBackup,
        category: l10n.navigation,
        icon: Icons.cloud_sync_outlined,
        onSelect: () => _selectDestination(SidebarDestination.backup),
      ),
      CommandAction(
        title: l10n.openSettings,
        category: l10n.navigation,
        icon: Icons.settings_outlined,
        activator: const SingleActivator(
          LogicalKeyboardKey.comma,
          control: true,
        ),
        onSelect: () => _selectDestination(SidebarDestination.settings),
      ),
      CommandAction(
        title: l10n.createSnapshot,
        category: l10n.safety,
        icon: Icons.camera_alt_outlined,
        onSelect: _createSnapshot,
      ),
    ];
  }

  Future<void> _createSnapshot() async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(backupProvider.notifier)
          .createManualSnapshot(l10n.settingsSnapshotNote);
      if (mounted) {
        AppToast.show(
          context,
          message: l10n.manualSnapshotCreated,
          type: AppToastType.success,
        );
      }
    } catch (error) {
      if (mounted) {
        AppToast.show(
          context,
          message: l10n.snapshotFailed('$error'),
          type: AppToastType.error,
        );
      }
    }
  }

  void _selectDestination(SidebarDestination destination) {
    if (destination == SidebarDestination.planner &&
        ref.read(activeAccountProvider)?.gameId != GameId.genshinImpact) {
      return;
    }
    if (_currentDestination == destination) return;
    setState(() {
      _visitedDestinations.add(destination);
      _currentDestination = destination;
    });
  }

  Future<void> _openImportMenu() async {
    if (_showGlobalImportAlreadyRunning()) return;
    final source = await ImportSourceDialog.show(
      context,
      gameId:
          ref.read(activeAccountProvider)?.gameId ??
          ref.read(activeGameIdProvider),
    );
    if (!mounted || source == null) return;
    switch (source) {
      case ImportSource.genshinClient:
        _openAutomaticImportDialog();
        return;
      case ImportSource.uigfFile:
        await showUigfImportFlow(context, ref);
        return;
      case ImportSource.fullArchive:
        await showFullArchiveRestoreFlow(context, ref);
        return;
    }
  }

  void _openAutomaticImportDialog() {
    if (_showGlobalImportAlreadyRunning()) return;
    final l10n = AppLocalizations.of(context);
    ImportDialog.show(
      context,
      gameId:
          ref.read(activeAccountProvider)?.gameId ??
          ref.read(activeGameIdProvider),
      onImportSuccess: () {
        ref.read(wishHistoryProvider.notifier).loadWishes();
        final result = ref.read(importStateProvider).result;
        final count = result?.inserted ?? 0;
        final gaps = result?.unresolvedHistoricalGaps ?? 0;
        AppToast.show(
          context,
          message: gaps > 0
              ? l10n.historyGapsToast(gaps)
              : count > 0
              ? l10n.newWishesImportedToast(count)
              : l10n.wishesUpToDateToast,
          type: gaps > 0 ? AppToastType.warning : AppToastType.success,
        );
      },
      onNavigateToHistory: () {
        _selectDestination(SidebarDestination.wishes);
      },
    );
  }

  void _showAccountSwitcher() {
    AccountSwitcherDialog.show(context, onAddAccount: _openAddAccountDialog);
  }

  Future<void> _openAddAccountDialog() async {
    if (_showGlobalImportAlreadyRunning()) return;
    final gameId = await GameSelectionDialog.show(context);
    if (!mounted || gameId == null) return;
    ref.read(activeGameIdProvider.notifier).select(gameId);
    final l10n = AppLocalizations.of(context);
    ImportDialog.show(
      context,
      mode: ImportDialogMode.addAccount,
      gameId: gameId,
      onImportSuccess: () {
        ref.invalidate(activeAccountBootstrapProvider);
        ref.read(wishHistoryProvider.notifier).loadWishes();
        final account = ref.read(importStateProvider).result?.account;
        AppToast.show(
          context,
          message: account == null
              ? l10n.wishesUpToDateToast
              : l10n.accountAddedAndSelected(account.uid),
          type: AppToastType.success,
        );
      },
      onNavigateToHistory: () {
        _selectDestination(SidebarDestination.wishes);
      },
    );
  }

  bool _showGlobalImportAlreadyRunning() {
    final execution = ref.read(importExecutionGateProvider);
    if (!execution.isRunning) return false;
    AppToast.show(
      context,
      message: AppLocalizations.of(context).globalImportAlreadyRunning,
      type: AppToastType.info,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final importExecution = ref.watch(importExecutionGateProvider);
    final activeAccount = ref.watch(activeAccountProvider);
    final isGenshin = activeAccount?.gameId == GameId.genshinImpact;
    ref.listen(activeAccountProvider, (_, next) {
      if (next?.gameId != GameId.genshinImpact &&
          _currentDestination == SidebarDestination.planner) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _selectDestination(SidebarDestination.overview);
        });
      }
    });

    return CallbackShortcuts(
      bindings: {
        for (final command in _commands())
          if (command.activator != null) command.activator!: command.onSelect,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openCommandPalette,
        const SingleActivator(LogicalKeyboardKey.keyE, control: true): () =>
            _selectDestination(SidebarDestination.backup),
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
            ref.read(wishHistoryProvider.notifier).undoDelete(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: context.appColors.background,
          body: Column(
            children: [
              // Top Window Title Bar
              DesktopTitleBar(
                onOpenCommandPalette: _openCommandPalette,
                onOpenImport: importExecution.isRunning
                    ? null
                    : _openImportMenu,
                onAddAccount: importExecution.isRunning
                    ? null
                    : _openAddAccountDialog,
              ),

              // Shell Body (Sidebar + Content Area)
              Expanded(
                child: Row(
                  children: [
                    DesktopSidebar(
                      currentDestination: _currentDestination,
                      onDestinationSelected: _selectDestination,
                      isCollapsed: settings.collapseSidebar,
                      onToggleCollapse: () => settingsNotifier.toggleSidebar(),
                      activeAccount: activeAccount,
                      onSwitchAccount: _showAccountSwitcher,
                      showPlanner: isGenshin,
                    ),

                    // Responsive Content Area
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1600),
                          child: IndexedStack(
                            index: _currentDestination.index,
                            sizing: StackFit.expand,
                            children: [
                              for (final destination
                                  in SidebarDestination.values)
                                _visitedDestinations.contains(destination)
                                    ? _screens[destination.index]
                                    : const SizedBox.shrink(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
