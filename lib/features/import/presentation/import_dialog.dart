import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../ui/tokens/app_tokens.dart';
import '../../../../ui/components/app_dialog.dart';
import '../../../../ui/components/app_button.dart';
import '../../../../ui/components/app_progress_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../domain/models/import_progress.dart';
import '../../../../domain/games/game_id.dart';
import '../../../../domain/services/local_game_bridge.dart';
import '../../../../domain/games/hoyo_game_profile.dart';
import '../providers/import_state_provider.dart';

enum ImportDialogMode { synchronize, addAccount }

class ImportDialog extends ConsumerStatefulWidget {
  final VoidCallback onImportSuccess;
  final VoidCallback? onNavigateToHistory;
  final ImportDialogMode mode;
  final GameId gameId;

  const ImportDialog({
    super.key,
    required this.onImportSuccess,
    this.onNavigateToHistory,
    this.mode = ImportDialogMode.synchronize,
    this.gameId = GameId.genshinImpact,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onImportSuccess,
    VoidCallback? onNavigateToHistory,
    ImportDialogMode mode = ImportDialogMode.synchronize,
    GameId gameId = GameId.genshinImpact,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppDialog.show(
      context: context,
      title: gameId == GameId.genshinImpact
          ? mode == ImportDialogMode.addAccount
                ? l10n.addAccountFromGenshin
                : l10n.automaticWishImport
          : mode == ImportDialogMode.addAccount
          ? l10n.addGameAccount
          : l10n.automaticGachaImport,
      subtitle: mode == ImportDialogMode.addAccount
          ? gameId == GameId.genshinImpact
                ? l10n.addAccountFromGenshinSubtitle
                : l10n.addGameAccountSubtitle
          : gameId == GameId.genshinImpact
          ? l10n.automaticWishImportSubtitle
          : l10n.automaticGachaImportSubtitle,
      barrierDismissible: false,
      showCloseButton: false,
      content: ImportDialog(
        onImportSuccess: onImportSuccess,
        onNavigateToHistory: onNavigateToHistory,
        mode: mode,
        gameId: gameId,
      ),
    );
  }

  @override
  ConsumerState<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends ConsumerState<ImportDialog> {
  bool _showErrorDetails = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(importStateProvider.notifier);
      notifier.reset(
        intent: widget.mode == ImportDialogMode.addAccount
            ? LocalImportIntent.addOrReconnectAccount
            : LocalImportIntent.synchronizeSelectedAccount,
      );
      notifier.checkGameStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final importState = ref.watch(importStateProvider);

    if (importState.isSuccess && importState.result != null) {
      return _buildSuccessView(importState);
    }

    if (importState.isError) {
      return _buildErrorView(importState);
    }

    if (importState.isImporting) {
      return _buildImportingView(importState);
    }

    return _buildDetectionView(importState);
  }

  Widget _buildDetectionView(ImportUiState state) {
    final l10n = AppLocalizations.of(context);
    final det = state.detectionResult;
    final isChecking = state.isCheckingStatus;
    final isInstalled = det?.isLogFound ?? false;
    final isRunning = det?.isGameRunning ?? false;
    final isCacheReady = det?.isWishHistoryAvailable ?? false;
    final isAddingAccount = widget.mode == ImportDialogMode.addAccount;
    final game = HoyoGameProfile.forGame(widget.gameId);
    final isGenshin = game.gameId == HoyoGameProfile.genshin.gameId;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Game Detection Status Indicators
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border12,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.gameClientDetection,
                    style: AppTypography.labelLarge.copyWith(
                      color: context.appColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isChecking)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                          context.appColors.goldAccent,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing12),
              _DetectionStatusRow(
                label: isInstalled
                    ? isGenshin
                          ? l10n.genshinInstallationDetected
                          : l10n.gameInstallationDetected(game.displayName)
                    : isGenshin
                    ? l10n.searchingGenshinInstallation
                    : l10n.searchingGameInstallation(game.displayName),
                isDetected: isInstalled,
              ),
              const SizedBox(height: AppSpacing.spacing8),
              _DetectionStatusRow(
                label: isRunning
                    ? l10n.gameRunning(det?.processName ?? game.displayName)
                    : l10n.gameNotRunningCacheWorks,
                isDetected: isRunning,
                neutralIfFalse: true,
              ),
              const SizedBox(height: AppSpacing.spacing8),
              _DetectionStatusRow(
                label: isCacheReady
                    ? isGenshin
                          ? l10n.wishCacheReady
                          : l10n.historyCacheReady(game.historyName)
                    : isGenshin
                    ? l10n.wishCacheNotReady
                    : l10n.historyCacheNotReady(game.historyName),
                isDetected: isCacheReady,
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing16),

        // Instructions banner if cache is not ready
        if ((isAddingAccount || !isCacheReady) && !isChecking) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.spacing12),
            decoration: BoxDecoration(
              color: context.appColors.warning.withOpacity(0.08),
              borderRadius: AppRadius.border8,
              border: Border.all(
                color: context.appColors.warning.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: context.appColors.warning,
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Text(
                      isAddingAccount
                          ? l10n.prepareNewAccount
                          : isGenshin
                          ? l10n.prepareWishHistory
                          : l10n.prepareGameHistory(game.historyName),
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.spacing8),
                Text(
                  isAddingAccount
                      ? isGenshin
                            ? l10n.prepareNewAccountSteps
                            : l10n.prepareGameAccountSteps(
                                game.displayName,
                                game.historyName,
                              )
                      : isGenshin
                      ? l10n.prepareWishHistorySteps
                      : l10n.prepareGameHistorySteps(
                          game.displayName,
                          game.historyName,
                        ),
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.spacing16),
        ],

        // Privacy note
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing12),
          decoration: BoxDecoration(
            color: context.appColors.goldAccentGlow.withOpacity(0.04),
            borderRadius: AppRadius.border8,
            border: Border.all(
              color: context.appColors.goldAccent.withOpacity(0.2),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.privacy_tip_outlined,
                size: 16,
                color: context.appColors.goldAccent,
              ),
              const SizedBox(width: AppSpacing.spacing10),
              Expanded(
                child: Text(
                  l10n.privacyPromise,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    height: 1.4,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing24),

        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.spacing8,
          runSpacing: AppSpacing.spacing8,
          children: [
            AppButton(
              label: l10n.checkAgain,
              icon: const Icon(Icons.refresh, size: 16),
              variant: AppButtonVariant.ghost,
              isLoading: isChecking,
              onPressed: () =>
                  ref.read(importStateProvider.notifier).checkGameStatus(),
            ),
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              label: isAddingAccount
                  ? l10n.detectAndAddAccount
                  : l10n.importWishes,
              icon: const Icon(Icons.download),
              variant: AppButtonVariant.primary,
              onPressed: (isCacheReady && !isChecking)
                  ? () => ref.read(importStateProvider.notifier).startImport()
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImportingView(ImportUiState state) {
    final l10n = AppLocalizations.of(context);
    final progress = state.currentProgress;
    final frac = progress?.progressFraction;
    final message = _localizedProgressMessage(l10n, progress);
    final currentBanner = progress?.currentBannerName;

    // Step indicators
    final currentStage = progress?.stage ?? 'init';
    final isCacheDone =
        currentStage != 'detecting' &&
        currentStage != 'reading_cache' &&
        currentStage != 'init';
    final isConnectDone = isCacheDone && currentStage != 'connecting';
    final isDownloadDone = isConnectDone && currentStage != 'downloading';
    final isSavingDone = currentStage == 'completed';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('import-progress-panel'),
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border12,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation(
                        context.appColors.goldAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing12),
                  Expanded(
                    child: Text(
                      l10n.importInProgress,
                      style: AppTypography.labelLarge.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (currentBanner != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.goldAccent.withOpacity(0.12),
                        borderRadius: AppRadius.border4,
                        border: Border.all(
                          color: context.appColors.goldAccent.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        currentBanner,
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.goldAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (progress != null && progress.itemsFetched > 0) ...[
                    const SizedBox(width: AppSpacing.spacing8),
                    Text(
                      l10n.itemsFound(progress.itemsFetched),
                      style: AppTypography.numberTable.copyWith(
                        color: context.appColors.goldAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.spacing16),
              Text(
                // The trailing line break reserves two typographic lines
                // without coupling the dialog to a hard-coded pixel height.
                // Short and wrapped progress messages therefore occupy the
                // same space while the importer moves between stages.
                '$message\n',
                key: const Key('import-progress-message'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.goldAccentLight,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing10),
              AppProgressBar(
                value: frac ?? 0.5,
                height: 6,
                variant: AppProgressVariant.gold,
              ),
              const SizedBox(height: AppSpacing.spacing16),
              // Step Indicators
              _ImportStepIndicator(
                label: l10n.stepReadCache,
                isCompleted: isCacheDone,
                isActive:
                    currentStage == 'detecting' ||
                    currentStage == 'reading_cache' ||
                    currentStage == 'init',
              ),
              const SizedBox(height: 6),
              _ImportStepIndicator(
                label: l10n.stepConnect,
                isCompleted: isConnectDone,
                isActive: currentStage == 'connecting',
              ),
              const SizedBox(height: 6),
              _ImportStepIndicator(
                label: l10n.stepDownload,
                isCompleted: isDownloadDone,
                isActive: currentStage == 'downloading',
              ),
              const SizedBox(height: 6),
              _ImportStepIndicator(
                label: l10n.stepSave,
                isCompleted: isSavingDone,
                isActive: currentStage == 'saving',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.spacing24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.doNotCloseApplication,
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.spacing12),
            AppButton(
              label: l10n.cancelImport,
              icon: const Icon(Icons.cancel_outlined, size: 16),
              variant: AppButtonVariant.ghost,
              onPressed: () {
                ref.read(importStateProvider.notifier).cancelImport();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessView(ImportUiState state) {
    final l10n = AppLocalizations.of(context);
    final result = state.result!;
    final account = result.account;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.appColors.successBg,
            borderRadius: AppRadius.border12,
            border: Border.all(
              color: context.appColors.success.withOpacity(0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: context.appColors.success,
                size: 30,
              ),
              const SizedBox(width: AppSpacing.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.mode == ImportDialogMode.addAccount
                          ? l10n.accountAddedAndSelected(account?.uid ?? 'UID')
                          : l10n.importCompleted,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      account != null
                          ? l10n.targetAccountSummary(
                              account.uid,
                              account.server,
                            )
                          : l10n.pityUpdatedAuthDiscarded,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing16),

        // Summary Cards
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing12),
          decoration: BoxDecoration(
            color: context.appColors.surfaceCard,
            borderRadius: AppRadius.border12,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: Column(
            children: [
              if (account != null) ...[
                _ResultItem(
                  label: l10n.targetAccount,
                  value: 'UID ${account.uid} (${account.server})',
                ),
                Divider(height: 12, color: context.appColors.borderSubtle),
              ],
              _ResultItem(
                label: l10n.totalRecordsScanned,
                value: l10n.wishesValue(result.detected),
              ),
              Divider(height: 12, color: context.appColors.borderSubtle),
              _ResultItem(
                label: l10n.newUnrecordedWishes,
                value: l10n.newWishesValue(result.inserted),
                isHighlight: true,
              ),
              Divider(height: 12, color: context.appColors.borderSubtle),
              _ResultItem(
                label: l10n.alreadyInLocalDatabase,
                value: l10n.duplicatesValue(result.duplicates),
              ),
              Divider(height: 12, color: context.appColors.borderSubtle),
              _ResultItem(
                label: l10n.remotePagesRequested,
                value: l10n.pagesValue(result.pagesFetched),
              ),
              if (result.incrementalBanners > 0) ...[
                Divider(height: 12, color: context.appColors.borderSubtle),
                _ResultItem(
                  label: l10n.fastIncrementalBanners,
                  value: '${result.incrementalBanners}',
                  isHighlight: true,
                ),
              ],
              if (result.preservedBeyondRemoteWindow > 0) ...[
                Divider(height: 12, color: context.appColors.borderSubtle),
                _ResultItem(
                  label: l10n.olderWishesPreserved,
                  value: '${result.preservedBeyondRemoteWindow}',
                ),
              ],
              if (result.unresolvedHistoricalGaps > 0) ...[
                Divider(height: 12, color: context.appColors.borderSubtle),
                _ResultItem(
                  label: l10n.historicalGapsNeedRepair,
                  value: '${result.unresolvedHistoricalGaps}',
                ),
              ],
              if (result.conflicts > 0) ...[
                Divider(height: 12, color: context.appColors.borderSubtle),
                _ResultItem(
                  label: l10n.dataConflictsDetected,
                  value: l10n.conflictsValue(result.conflicts),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing16),

        // Authkey discarded banner
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing12,
            vertical: AppSpacing.spacing8,
          ),
          decoration: BoxDecoration(
            color: context.appColors.goldAccent.withOpacity(0.06),
            borderRadius: AppRadius.border8,
            border: Border.all(
              color: context.appColors.goldAccent.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 14,
                color: context.appColors.goldAccent,
              ),
              const SizedBox(width: AppSpacing.spacing8),
              Expanded(
                child: Text(
                  l10n.authkeyDiscardedExplanation,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacing24),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.spacing8,
          runSpacing: AppSpacing.spacing8,
          children: [
            AppButton(
              label: l10n.done,
              variant: AppButtonVariant.ghost,
              onPressed: () {
                widget.onImportSuccess();
                Navigator.of(context).pop();
              },
            ),
            AppButton(
              label: l10n.viewInHistory,
              icon: const Icon(Icons.history, size: 16),
              variant: AppButtonVariant.primary,
              onPressed: () {
                widget.onImportSuccess();
                widget.onNavigateToHistory?.call();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorView(ImportUiState state) {
    final l10n = AppLocalizations.of(context);
    final game = HoyoGameProfile.forGame(widget.gameId);
    final isGenshin = game.gameId == HoyoGameProfile.genshin.gameId;
    final errorMsg = switch (state.errorKind) {
      ImportFailureKind.gameStatus =>
        isGenshin
            ? l10n.gameStatusCheckFailed
            : l10n.gameStatusCheckFailedFor(game.displayName),
      ImportFailureKind.accountIdentity =>
        isGenshin
            ? l10n.accountIdentityUnavailable
            : l10n.accountIdentityUnavailableFor(game.historyName),
      ImportFailureKind.accountMismatch =>
        isGenshin
            ? l10n.selectedAccountUnavailable
            : l10n.selectedAccountUnavailableFor(game.historyName),
      ImportFailureKind.expiredSession =>
        isGenshin
            ? l10n.expiredWishLink
            : l10n.gameSessionExpired(game.displayName, game.historyName),
      ImportFailureKind.invalidSession =>
        isGenshin
            ? l10n.invalidWishLink
            : l10n.gameSessionInvalid(game.displayName, game.historyName),
      ImportFailureKind.cacheMissing =>
        isGenshin
            ? l10n.wishCacheNotFoundError
            : l10n.gameCacheMissing(game.displayName, game.historyName),
      ImportFailureKind.network => l10n.syncNetworkUnavailable,
      ImportFailureKind.rateLimited => l10n.hoyoverseRateLimited,
      ImportFailureKind.other => state.errorMessage ?? l10n.genericImportError,
      null => state.errorMessage ?? l10n.genericImportError,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: context.appColors.dangerBg,
            borderRadius: AppRadius.border12,
            border: Border.all(
              color: context.appColors.danger.withOpacity(0.4),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                color: context.appColors.danger,
                size: 28,
              ),
              const SizedBox(width: AppSpacing.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.importFailed,
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    Text(
                      errorMsg,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (state.errorDetails != null) ...[
          const SizedBox(height: AppSpacing.spacing12),
          GestureDetector(
            onTap: () => setState(() => _showErrorDetails = !_showErrorDetails),
            child: Row(
              children: [
                Icon(
                  _showErrorDetails
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 16,
                  color: context.appColors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  _showErrorDetails ? l10n.hideDetails : l10n.technicalDetails,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (_showErrorDetails) ...[
            const SizedBox(height: AppSpacing.spacing6),
            Container(
              padding: const EdgeInsets.all(AppSpacing.spacing8),
              decoration: BoxDecoration(
                color: context.appColors.surfaceCard,
                borderRadius: AppRadius.border8,
                border: Border.all(color: context.appColors.borderCard),
              ),
              child: SelectableText(
                state.errorDetails!,
                style: AppTypography.numberTable.copyWith(
                  color: context.appColors.textMuted,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ],

        const SizedBox(height: AppSpacing.spacing24),

        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.spacing8,
          runSpacing: AppSpacing.spacing8,
          children: [
            AppButton(
              label: l10n.close,
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              label: l10n.tryAgain,
              icon: const Icon(Icons.refresh),
              variant: AppButtonVariant.primary,
              onPressed: () {
                ref
                    .read(importStateProvider.notifier)
                    .reset(
                      intent: widget.mode == ImportDialogMode.addAccount
                          ? LocalImportIntent.addOrReconnectAccount
                          : LocalImportIntent.synchronizeSelectedAccount,
                    );
                ref.read(importStateProvider.notifier).checkGameStatus();
              },
            ),
          ],
        ),
      ],
    );
  }

  String _localizedProgressMessage(
    AppLocalizations l10n,
    ImportProgress? progress,
  ) {
    if (progress == null) return l10n.importingWishes;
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
}

class _DetectionStatusRow extends StatelessWidget {
  final String label;
  final bool isDetected;
  final bool neutralIfFalse;

  const _DetectionStatusRow({
    required this.label,
    required this.isDetected,
    this.neutralIfFalse = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDetected
        ? context.appColors.success
        : (neutralIfFalse
              ? context.appColors.textMuted
              : context.appColors.danger);

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.spacing10),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: isDetected
                  ? context.appColors.textPrimary
                  : context.appColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _ResultItem({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.spacing12),
        Text(
          value,
          style: AppTypography.numberTable.copyWith(
            color: isHighlight
                ? context.appColors.success
                : context.appColors.textPrimary,
            fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ImportStepIndicator extends StatelessWidget {
  final String label;
  final bool isCompleted;
  final bool isActive;

  const _ImportStepIndicator({
    required this.label,
    required this.isCompleted,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color color;

    if (isCompleted) {
      icon = Icons.check_circle;
      color = context.appColors.success;
    } else if (isActive) {
      icon = Icons.arrow_right;
      color = context.appColors.goldAccent;
    } else {
      icon = Icons.circle_outlined;
      color = context.appColors.textMuted.withOpacity(0.5);
    }

    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppSpacing.spacing8),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: isCompleted
                ? context.appColors.textPrimary
                : (isActive
                      ? context.appColors.goldAccentLight
                      : context.appColors.textMuted),
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
