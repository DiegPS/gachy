import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/constants/brand_strings.dart';
import '../../domain/games/game_id.dart';
import '../../domain/games/hoyo_game_profile.dart';
import '../../domain/models/account.dart';
import '../tokens/app_tokens.dart';
import '../components/app_icon_button.dart';
import '../../features/accounts/providers/account_provider.dart';
import '../../features/accounts/presentation/account_switcher_dialog.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../features/import/providers/background_sync_provider.dart';
import '../../features/import/providers/import_execution_gate.dart';

class DesktopTitleBar extends ConsumerWidget {
  final VoidCallback onOpenCommandPalette;
  final VoidCallback? onOpenImport;
  final VoidCallback? onAddAccount;

  const DesktopTitleBar({
    super.key,
    required this.onOpenCommandPalette,
    required this.onOpenImport,
    this.onAddAccount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeAccount = ref.watch(activeAccountProvider);
    final backgroundSync = ref.watch(backgroundSyncProvider);
    final importExecution = ref.watch(importExecutionGateProvider);
    final l10n = AppLocalizations.of(context);

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: context.appColors.background,
        border: Border(
          bottom: BorderSide(color: context.appColors.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        children: [
          // App Icon & Brand
          const SizedBox(width: AppSpacing.spacing12),
          Image.asset(
            'assets/branding/gachy_store_logo.png',
            width: 20,
            height: 20,
            filterQuality: FilterQuality.high,
            semanticLabel: l10n.appTitle,
          ),
          const SizedBox(width: AppSpacing.spacing8),
          Text(
            BrandStrings.appName,
            style: AppTypography.titleSmall.copyWith(
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: AppSpacing.spacing16),

          // Active Account Pill
          _AccountSelectorPill(
            account: activeAccount,
            onTap: () =>
                AccountSwitcherDialog.show(context, onAddAccount: onAddAccount),
          ),
          if (activeAccount != null) ...[
            const SizedBox(width: AppSpacing.spacing4),
            AppIconButton(
              key: const Key('title-bar-add-account'),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              size: 28,
              tooltip: l10n.addNewAccountProfile,
              onPressed: importExecution.isRunning ? null : onAddAccount,
            ),
          ],

          // Draggable window area
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (details) {
                try {
                  if (Platform.isWindows) {
                    windowManager.startDragging();
                  }
                } catch (_) {}
              },
              onDoubleTap: () async {
                try {
                  if (Platform.isWindows) {
                    if (await windowManager.isMaximized()) {
                      await windowManager.unmaximize();
                    } else {
                      await windowManager.maximize();
                    }
                  }
                } catch (_) {}
              },
              child: const SizedBox.expand(),
            ),
          ),

          // Without an account the onboarding owns the first import: it asks
          // for the game first and shows full-screen progress. A sync button
          // here would skip both and guess Genshin.
          if (activeAccount != null) ...[
            _SyncStatusPill(
              state: backgroundSync,
              globalImport: importExecution,
              l10n: l10n,
              game: HoyoGameProfile.forGame(activeAccount.gameId),
              onTap: backgroundSync.isBusy || importExecution.isRunning
                  ? null
                  : () => ref.read(backgroundSyncProvider.notifier).syncNow(),
            ),
            const SizedBox(width: AppSpacing.spacing6),
          ],

          // Command Palette trigger
          AppIconButton(
            icon: const Icon(Icons.search),
            size: 30,
            tooltip: '${l10n.searchCommands} (Ctrl+K)',
            onPressed: onOpenCommandPalette,
          ),
          const SizedBox(width: AppSpacing.spacing4),

          // Quick Import trigger
          AppIconButton(
            icon: const Icon(Icons.download),
            size: 30,
            tooltip: '${l10n.importWishes} (Ctrl+I)',
            onPressed: importExecution.isRunning ? null : onOpenImport,
          ),
          const SizedBox(width: AppSpacing.spacing8),

          // Windows Window Controls
          const _WindowControls(),
        ],
      ),
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  final BackgroundSyncState state;
  final ImportExecutionState globalImport;
  final VoidCallback? onTap;
  final AppLocalizations l10n;
  final HoyoGameProfile game;

  const _SyncStatusPill({
    required this.game,
    required this.state,
    required this.globalImport,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final isOtherImportRunning = globalImport.isRunning && !state.isBusy;
    final (icon, label, color) = isOtherImportRunning
        ? (Icons.sync, l10n.importInProgress, context.appColors.goldAccent)
        : switch (state.status) {
            BackgroundSyncStatus.checkingCache => (
              Icons.manage_search,
              l10n.checkingCache,
              context.appColors.goldAccent,
            ),
            BackgroundSyncStatus.syncing => (
              Icons.sync,
              l10n.syncingWishes,
              context.appColors.goldAccent,
            ),
            BackgroundSyncStatus.success => (
              state.issue == BackgroundSyncIssue.differentAccount
                  ? Icons.account_circle_outlined
                  : state.issue == BackgroundSyncIssue.backupPending
                  ? Icons.cloud_sync_outlined
                  : Icons.check_circle_outline,
              state.issue == BackgroundSyncIssue.differentAccount
                  ? l10n.otherUidSynced
                  : state.issue == BackgroundSyncIssue.backupPending
                  ? l10n.backupPendingShort
                  : (state.result?.inserted ?? 0) > 0
                  ? l10n.syncNewWishes(state.result!.inserted)
                  : l10n.upToDate,
              state.issue == BackgroundSyncIssue.differentAccount ||
                      state.issue == BackgroundSyncIssue.backupPending
                  ? context.appColors.warning
                  : context.appColors.success,
            ),
            BackgroundSyncStatus.unavailable => (
              Icons.cloud_off_outlined,
              _isGenshin ? l10n.openGenshin : l10n.openGame(game.displayName),
              context.appColors.textMuted,
            ),
            BackgroundSyncStatus.error => (
              Icons.sync_problem_outlined,
              switch (state.issue) {
                BackgroundSyncIssue.credentialExpired ||
                BackgroundSyncIssue.credentialInvalid => l10n.openHistoryShort,
                BackgroundSyncIssue.network => l10n.offline,
                BackgroundSyncIssue.rateLimited => l10n.tryLater,
                _ => l10n.needsAttention,
              },
              context.appColors.warning,
            ),
            BackgroundSyncStatus.idle => (
              Icons.sync,
              l10n.syncWishes,
              context.appColors.textSecondary,
            ),
          };

    final content = Semantics(
      button: onTap != null,
      label: label,
      hint: state.message,
      liveRegion: state.isBusy || state.status == BackgroundSyncStatus.success,
      child: Material(
        key: const Key('background-sync-status'),
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderFull,
          child: Ink(
            height: 28,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing10,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: AppRadius.borderFull,
              border: Border.all(color: color.withOpacity(0.24)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.isBusy)
                  SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: color,
                    ),
                  )
                else
                  Icon(icon, size: 14, color: color),
                const SizedBox(width: AppSpacing.spacing6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 105),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Tooltip(
      message: _localizedMessage(),
      excludeFromSemantics: true,
      child: content,
    );
  }

  bool get _isGenshin => game.gameId == GameId.genshinImpact;

  String _localizedMessage() {
    if (globalImport.isRunning && !state.isBusy) {
      return l10n.globalImportAlreadyRunning;
    }
    if (state.issue == BackgroundSyncIssue.cacheMissing) {
      return _isGenshin
          ? l10n.syncCacheMissing
          : l10n.gameCacheMissing(game.displayName, game.historyName);
    }
    if (state.issue == BackgroundSyncIssue.credentialExpired) {
      return _isGenshin
          ? l10n.syncCredentialExpired
          : l10n.gameSessionExpired(game.displayName, game.historyName);
    }
    if (state.issue == BackgroundSyncIssue.credentialInvalid) {
      return _isGenshin
          ? l10n.syncCredentialInvalid
          : l10n.gameSessionInvalid(game.displayName, game.historyName);
    }
    if (state.issue == BackgroundSyncIssue.network) {
      return l10n.syncNetworkUnavailable;
    }
    if (state.issue == BackgroundSyncIssue.rateLimited) {
      return l10n.syncRateLimited;
    }
    if (state.issue == BackgroundSyncIssue.backupPending) {
      return l10n.backupPendingMessage;
    }
    if (state.status == BackgroundSyncStatus.checkingCache) {
      return l10n.launchSyncDescription;
    }
    if (state.status == BackgroundSyncStatus.syncing) {
      final progress = state.progress;
      if (progress == null) return l10n.syncingWishes;
      return switch (progress.stage) {
        'init' || 'detecting' || 'reading_cache' => l10n.progressReadingCache,
        'connecting' => l10n.progressConnecting,
        'downloading' => l10n.progressDownloading(
          progress.currentBannerName ?? l10n.wishHistory,
          progress.pagesFetched,
          progress.itemsFetched,
        ),
        'saving' => l10n.progressSaving,
        'backing_up' => l10n.progressBackingUp,
        'completed' => l10n.progressCompleted,
        _ => l10n.progressGeneric,
      };
    }
    if (state.status == BackgroundSyncStatus.error) {
      return l10n.syncUnexpected;
    }
    if (state.status == BackgroundSyncStatus.idle) {
      return l10n.syncWishes;
    }
    final result = state.result;
    if (result == null) return l10n.upToDate;
    final account = result.account?.maskedUid ?? 'UID';
    final parts = <String>[
      account,
      result.inserted > 0 ? l10n.syncNewWishes(result.inserted) : l10n.upToDate,
      l10n.syncPageCount(result.pagesFetched),
    ];
    final names = {
      '301': l10n.characterBannerShort,
      '302': l10n.weaponBannerShort,
      '200': l10n.standardBannerShort,
      '500': l10n.chronicledBannerShort,
    };
    for (final entry in result.bannerPagesFetched.entries) {
      parts.add(
        '${names[entry.key] ?? entry.key}: +${result.bannerInserted[entry.key] ?? 0} / ${entry.value}p',
      );
    }
    return parts.join(' · ');
  }
}

class _AccountSelectorPill extends StatefulWidget {
  final Account? account;
  final VoidCallback onTap;

  const _AccountSelectorPill({required this.account, required this.onTap});

  @override
  State<_AccountSelectorPill> createState() => _AccountSelectorPillState();
}

class _AccountSelectorPillState extends State<_AccountSelectorPill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing10,
            vertical: AppSpacing.spacing4,
          ),
          decoration: BoxDecoration(
            color: _isHovered
                ? context.appColors.surfaceCardHover
                : context.appColors.surfaceCard,
            borderRadius: AppRadius.borderFull,
            border: Border.all(
              color: _isHovered
                  ? context.appColors.goldAccent.withOpacity(0.4)
                  : context.appColors.borderCard,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: context.appColors.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing6),
              Text(
                widget.account == null
                    ? AppLocalizations.of(context).selectAccount
                    : '${widget.account!.gameId.displayName} · ${widget.account!.displayName}',
                style: AppTypography.labelSmall.copyWith(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 14,
                color: context.appColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WindowControls extends StatelessWidget {
  const _WindowControls();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Minimize
        _WindowControlButton(
          icon: Icons.minimize,
          onTap: () async {
            try {
              if (Platform.isWindows) await windowManager.minimize();
            } catch (_) {}
          },
        ),
        // Maximize / Restore
        _WindowControlButton(
          icon: Icons.crop_square,
          onTap: () async {
            try {
              if (Platform.isWindows) {
                if (await windowManager.isMaximized()) {
                  await windowManager.unmaximize();
                } else {
                  await windowManager.maximize();
                }
              }
            } catch (_) {}
          },
        ),
        // Close
        _WindowControlButton(
          icon: Icons.close,
          isClose: true,
          onTap: () async {
            try {
              if (Platform.isWindows) await windowManager.close();
            } catch (_) {}
          },
        ),
      ],
    );
  }
}

class _WindowControlButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isClose;

  const _WindowControlButton({
    required this.icon,
    required this.onTap,
    this.isClose = false,
  });

  @override
  State<_WindowControlButton> createState() => _WindowControlButtonState();
}

class _WindowControlButtonState extends State<_WindowControlButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    Color iconColor = context.appColors.textSecondary;

    if (_isHovered) {
      if (widget.isClose) {
        bg = context.appColors.danger;
        iconColor = Colors.white;
      } else {
        bg = context.appColors.surfaceCardHover;
        iconColor = context.appColors.textPrimary;
      }
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 44,
          height: 38,
          color: bg,
          alignment: Alignment.center,
          child: Icon(widget.icon, size: 14, color: iconColor),
        ),
      ),
    );
  }
}
