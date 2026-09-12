import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/reference/banner_catalog.dart';
import '../../../domain/models/weapon_fate_state.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/games/game_id.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_bento_row.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_metric_card.dart';
import '../../../ui/components/app_dialog.dart';
import '../../../ui/components/app_toast.dart';
import '../providers/overview_provider.dart';
import 'widgets/hero_pity_card.dart';
import 'widgets/savings_summary_card.dart';
import 'widgets/next_target_card.dart';
import 'widgets/secondary_banners_row.dart';
import 'widgets/recent_five_stars_timeline.dart';
import '../../planner/presentation/widgets/resource_editor_dialog.dart';
import '../../wishes/presentation/widgets/five_star_detail_dialog.dart';
import '../../wishes/providers/wish_history_provider.dart';
import '../../statistics/providers/statistics_provider.dart';

import '../../accounts/providers/account_provider.dart';
import '../../import/providers/background_sync_provider.dart';
import '../../import/providers/import_execution_gate.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'widgets/first_run_onboarding.dart';

class OverviewScreen extends ConsumerWidget {
  final VoidCallback onOpenWishes;
  final VoidCallback onOpenPlanner;
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback? onAddAccount;

  const OverviewScreen({
    super.key,
    required this.onOpenWishes,
    required this.onOpenPlanner,
    this.onSyncFromGenshin,
    this.onImportUigf,
    this.onAddAccount,
  });

  Future<void> _showFatePointDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final accountId = ref.read(activeAccountIdProvider);
    final BannerEntry? loadedBanner;
    final WeaponFateState? current;
    try {
      loadedBanner = await ref.read(currentWeaponBannerProvider.future);
      if (!context.mounted) return;
      current = await ref.read(activeWeaponFateProvider.future);
    } catch (_) {
      if (context.mounted) {
        AppToast.show(
          context,
          message: l10n.fateConfigurationUnavailable,
          type: AppToastType.error,
        );
      }
      return;
    }
    if (!context.mounted) return;
    final banner = loadedBanner;
    if (banner == null || ref.read(activeAccountIdProvider) != accountId) {
      AppToast.show(
        context,
        message: l10n.fateConfigurationUnavailable,
        type: AppToastType.info,
      );
      return;
    }
    int? selected = current?.fatePoints;
    String? selectedWeapon = current?.selectedWeaponItemId;
    bool saving = false;

    AppDialog.show(
      context: context,
      title: l10n.epitomizedPathConfiguration,
      subtitle: l10n.epitomizedPathExplanation,
      content: StatefulBuilder(
        builder: (ctx, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue:
                  {
                    banner.featuredItemId,
                    banner.secondaryFeaturedItemId,
                  }.contains(selectedWeapon)
                  ? selectedWeapon
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.selectedWeapon,
                hintText: l10n.chooseWeapon,
              ),
              items: [
                DropdownMenuItem(
                  value: banner.featuredItemId,
                  child: Text(banner.featuredName),
                ),
                if (banner.secondaryFeaturedItemId != null &&
                    banner.secondaryFeaturedName != null)
                  DropdownMenuItem(
                    value: banner.secondaryFeaturedItemId,
                    child: Text(banner.secondaryFeaturedName!),
                  ),
              ],
              onChanged: saving
                  ? null
                  : (value) => setState(() {
                      if (selectedWeapon != value) selected = 0;
                      selectedWeapon = value;
                    }),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.currentFatePoints,
              style: AppTypography.labelMedium.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing12),
            RadioListTile<int?>(
              title: Text(l10n.unknownNotConfigured),
              subtitle: Text(l10n.doNotAssumeFatePoints),
              value: null,
              groupValue: selected,
              activeColor: context.appColors.goldAccent,
              onChanged: saving
                  ? null
                  : (val) => setState(() => selected = val),
            ),
            RadioListTile<int?>(
              title: Text(l10n.zeroFatePoints),
              subtitle: Text(l10n.zeroFatePointsExplanation),
              value: 0,
              groupValue: selected,
              activeColor: context.appColors.goldAccent,
              onChanged: saving
                  ? null
                  : (val) => setState(() => selected = val),
            ),
            RadioListTile<int?>(
              title: Text(l10n.guaranteedFatePoint),
              subtitle: Text(l10n.guaranteedFatePointExplanation),
              value: 1,
              groupValue: selected,
              activeColor: context.appColors.goldAccent,
              onChanged: saving
                  ? null
                  : (val) => setState(() => selected = val),
            ),
            const SizedBox(height: AppSpacing.spacing16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.ghost,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppButton(
                  label: l10n.saveConfiguration,
                  variant: AppButtonVariant.primary,
                  onPressed:
                      saving || (selected != null && selectedWeapon == null)
                      ? null
                      : () async {
                          setState(() => saving = true);
                          try {
                            await ref
                                .read(activeWeaponFateProvider.notifier)
                                .save(
                                  accountId: accountId,
                                  bannerId: banner.id,
                                  points: selected,
                                  selectedWeaponItemId: selectedWeapon,
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (error) {
                            if (ctx.mounted) {
                              setState(() => saving = false);
                              AppToast.show(
                                ctx,
                                message: l10n.couldNotSaveFatePoints('$error'),
                                type: AppToastType.error,
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeAccount = ref.watch(activeAccountProvider);
    if (activeAccount == null) {
      final persistedAccount = ref.watch(activeAccountBootstrapProvider);
      final launchSync = ref.watch(backgroundSyncProvider);
      final syncCanStillCreateAccount =
          launchSync.status == BackgroundSyncStatus.checkingCache ||
          launchSync.status == BackgroundSyncStatus.syncing ||
          (launchSync.status == BackgroundSyncStatus.success &&
              launchSync.result?.account != null);
      if (persistedAccount.isLoading ||
          persistedAccount.asData?.value != null ||
          syncCanStillCreateAccount) {
        return const _OverviewStartupGate();
      }
      final importExecution = ref.watch(importExecutionGateProvider);
      return FirstRunOnboarding(
        onSyncFromGenshin: importExecution.isRunning ? null : onSyncFromGenshin,
        onImportUigf: importExecution.isRunning ? null : onImportUigf,
        onAddAccount: importExecution.isRunning ? null : onAddAccount,
      );
    }

    final state = ref.watch(overviewProvider);
    final stats = ref.watch(statisticsProvider);
    final isGenshin = activeAccount.gameId == GameId.genshinImpact;
    final currentCharacterBanners = isGenshin
        ? ref.watch(currentCharacterBannersProvider).value ?? const []
        : const <BannerEntry>[];
    final primaryCharacterBanner = currentCharacterBanners.isEmpty
        ? null
        : currentCharacterBanners.first;
    final secondaryCharacterBanner = currentCharacterBanners.length > 1
        ? currentCharacterBanners[1]
        : null;
    final currentWeaponBanner = isGenshin
        ? ref.watch(currentWeaponBannerProvider).value
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Header with Quick Actions
          AppSectionHeader(
            title: l10n.overviewTitle,
            subtitle: l10n.overviewSubtitle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: l10n.wishHistory,
                  icon: const Icon(Icons.list_alt),
                  variant: AppButtonVariant.secondary,
                  onPressed: onOpenWishes,
                ),
                const SizedBox(width: AppSpacing.spacing8),
                if (isGenshin)
                  AppButton(
                    label: l10n.openPlanner,
                    icon: const Icon(Icons.calendar_today_outlined),
                    variant: AppButtonVariant.primary,
                    onPressed: onOpenPlanner,
                  ),
              ],
            ),
          ),

          LayoutBuilder(
            builder: (context, constraints) {
              final hero = HeroPityCard(
                pityInfo: state.characterPity,
                featuredCharacterName: primaryCharacterBanner?.featuredName,
                canonicalItemId: primaryCharacterBanner?.featuredItemId,
                secondaryFeaturedCharacterName:
                    secondaryCharacterBanner?.featuredName,
                secondaryCanonicalItemId:
                    secondaryCharacterBanner?.featuredItemId,
              );
              final savings = isGenshin
                  ? SavingsSummaryCard(
                      resources: state.resources,
                      hasPlannerTarget: state.nextTargetPlan != null,
                      onOpenPlanner: onOpenPlanner,
                      onEdit: () => ResourceEditorDialog.show(
                        context,
                        state.resources.rawResources,
                      ),
                    )
                  : null;
              Widget paired(
                Widget left,
                Widget right, {
                int leftFlex = 6,
                int rightFlex = 4,
              }) => AppBentoRow(
                left: left,
                right: right,
                leftFlex: leftFlex,
                rightFlex: rightFlex,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (savings == null)
                    hero
                  else if (constraints.maxWidth >= 960)
                    paired(hero, savings)
                  else ...[
                    hero,
                    const SizedBox(height: AppSpacing.spacing16),
                    savings,
                  ],
                ],
              );
            },
          ),

          const SizedBox(height: AppSpacing.spacing16),

          // The strongest visual and most personal data follows the main hero.
          RecentFiveStarsTimeline(
            recentFiveStars: state.recentFiveStars,
            server: activeAccount.server,
            uid: activeAccount.uid,
            onSelectWish: (wish) {
              FiveStarDetailDialog.show(
                context,
                wish,
                server: activeAccount.server,
                uid: activeAccount.uid,
                onAcquisitionContextChanged: (acquisitionContext) async {
                  await ref
                      .read(wishHistoryProvider.notifier)
                      .setAcquisitionContext(wish, acquisitionContext);
                  if (!context.mounted) return;
                  AppToast.show(
                    context,
                    message:
                        acquisitionContext ==
                            AcquisitionContext.nonGuaranteedFeatured
                        ? l10n.acquisitionWinSavedFor(wish.itemName)
                        : acquisitionContext == AcquisitionContext.offBannerLoss
                        ? l10n.acquisitionLossSavedFor(wish.itemName)
                        : l10n.acquisitionGuaranteeSavedFor(wish.itemName),
                    type: AppToastType.info,
                  );
                },
                onRadianceResolutionChanged: wish.bannerType.isGenshin
                    ? (resolution) async {
                        await ref
                            .read(wishHistoryProvider.notifier)
                            .setRadianceResolution(wish, resolution);
                        if (!context.mounted) return;
                        AppToast.show(
                          context,
                          message: resolution == RadianceResolution.confirmed
                              ? l10n.radianceConfirmedFor(wish.itemName)
                              : l10n.normalFiftyFiftyConfirmedFor(
                                  wish.itemName,
                                ),
                          type: AppToastType.info,
                        );
                      }
                    : null,
              );
            },
          ),

          const SizedBox(height: AppSpacing.spacing16),

          SecondaryBannersRow(
            weaponPity: state.weaponPity,
            standardPity: state.standardPity,
            weaponBanner: currentWeaponBanner,
            onOpenWishes: onOpenWishes,
            onConfigureFatePoints: isGenshin
                ? () => _showFatePointDialog(context, ref)
                : null,
          ),

          if (isGenshin && state.nextTargetPlan != null) ...[
            const SizedBox(height: AppSpacing.spacing16),
            NextTargetCard(
              planResult: state.nextTargetPlan,
              availableWishes: state.resources.executableWishes,
              onOpenPlanner: onOpenPlanner,
            ),
          ],

          const SizedBox(height: AppSpacing.spacing24),

          // Quick Insights Row
          LayoutBuilder(
            builder: (context, constraints) {
              final avgText = stats.averageFiveStarPity > 0
                  ? l10n.pullCount(stats.averageFiveStarPity)
                  : '-';
              final medianText = stats.medianPity > 0
                  ? l10n.medianPityValue(stats.medianPity)
                  : l10n.noFiveStarPulls;
              final winRateText =
                  stats.totalFiveStars > 0 &&
                      (stats.fiftyFiftyWins + stats.fiftyFiftyLosses) > 0
                  ? '${stats.winRatePercentage}%'
                  : '-';
              final fiftyFiftySubtext = l10n.winsAndLosses(
                stats.fiftyFiftyWins,
                stats.fiftyFiftyLosses,
              );

              final cards = <Widget>[
                AppMetricCard(
                  label: l10n.totalWishesTracked,
                  value: '${state.totalWishes}',
                  subtext: l10n.acrossAllBannerCategories,
                  icon: const Icon(Icons.history),
                ),
                AppMetricCard(
                  label: l10n.averageFiveStarPity,
                  value: avgText,
                  subtext: medianText,
                  icon: const Icon(Icons.auto_awesome),
                  valueColor: context.appColors.goldAccentLight,
                ),
                AppMetricCard(
                  label: l10n.fiftyFiftyWinRate,
                  value: winRateText,
                  subtext: fiftyFiftySubtext,
                  icon: const Icon(Icons.pie_chart_outline),
                  valueColor: context.appColors.success,
                ),
              ];

              if (constraints.maxWidth < 900) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < cards.length; index++) ...[
                      if (index > 0)
                        const SizedBox(height: AppSpacing.spacing16),
                      cards[index],
                    ],
                  ],
                );
              }

              return Row(
                children: [
                  for (var index = 0; index < cards.length; index++) ...[
                    if (index > 0) const SizedBox(width: AppSpacing.spacing16),
                    Expanded(child: cards[index]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OverviewStartupGate extends ConsumerWidget {
  const _OverviewStartupGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sync = ref.watch(backgroundSyncProvider);
    return Center(
      key: const Key('overview-startup-gate'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: context.appColors.goldAccent,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing12),
          Text(
            _progressMessage(l10n, sync),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            sync.status == BackgroundSyncStatus.checkingCache
                ? l10n.launchSyncDescription
                : l10n.doNotCloseApplication,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  String _progressMessage(AppLocalizations l10n, BackgroundSyncState state) {
    if (state.status == BackgroundSyncStatus.checkingCache) {
      return l10n.launchSyncChecking;
    }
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
}
