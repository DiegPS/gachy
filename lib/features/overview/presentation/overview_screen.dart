import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/wish.dart';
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
import '../../accounts/presentation/account_switcher_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';

class OverviewScreen extends ConsumerWidget {
  final VoidCallback onOpenWishes;
  final VoidCallback onOpenPlanner;
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;

  const OverviewScreen({
    super.key,
    required this.onOpenWishes,
    required this.onOpenPlanner,
    this.onSyncFromGenshin,
    this.onImportUigf,
  });

  void _showFatePointDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentPoints = ref.read(weaponFatePointsProvider);
    int? selected = currentPoints;

    AppDialog.show(
      context: context,
      title: l10n.epitomizedPathConfiguration,
      subtitle: l10n.epitomizedPathExplanation,
      content: StatefulBuilder(
        builder: (ctx, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              onChanged: (val) => setState(() => selected = val),
            ),
            RadioListTile<int?>(
              title: Text(l10n.zeroFatePoints),
              subtitle: Text(l10n.zeroFatePointsExplanation),
              value: 0,
              groupValue: selected,
              activeColor: context.appColors.goldAccent,
              onChanged: (val) => setState(() => selected = val),
            ),
            RadioListTile<int?>(
              title: Text(l10n.guaranteedFatePoint),
              subtitle: Text(l10n.guaranteedFatePointExplanation),
              value: 1,
              groupValue: selected,
              activeColor: context.appColors.goldAccent,
              onChanged: (val) => setState(() => selected = val),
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
                  onPressed: () async {
                    try {
                      await ref
                          .read(weaponFatePointsProvider.notifier)
                          .setFatePoints(selected);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    } catch (error) {
                      if (ctx.mounted) {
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
      return _EmptyOverviewOnboarding(
        onSyncFromGenshin: onSyncFromGenshin,
        onImportUigf: onImportUigf,
        onCreateManual: () => AccountSwitcherDialog.show(context),
      );
    }

    final state = ref.watch(overviewProvider);
    final stats = ref.watch(statisticsProvider);
    final currentCharacterBanners =
        ref.watch(currentCharacterBannersProvider).value ?? const [];
    final primaryCharacterBanner = currentCharacterBanners.isEmpty
        ? null
        : currentCharacterBanners.first;
    final secondaryCharacterBanner = currentCharacterBanners.length > 1
        ? currentCharacterBanners[1]
        : null;
    final currentWeaponBanner = ref.watch(currentWeaponBannerProvider).value;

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
              final savings = SavingsSummaryCard(
                resources: state.resources,
                hasPlannerTarget: state.nextTargetPlan != null,
                onOpenPlanner: onOpenPlanner,
                onEdit: () => ResourceEditorDialog.show(
                  context,
                  state.resources.rawResources,
                ),
              );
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
                  if (constraints.maxWidth >= 960)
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
                onRadianceResolutionChanged: (resolution) async {
                  await ref
                      .read(wishHistoryProvider.notifier)
                      .setRadianceResolution(wish, resolution);
                  if (!context.mounted) return;
                  AppToast.show(
                    context,
                    message: resolution == RadianceResolution.confirmed
                        ? l10n.radianceConfirmedFor(wish.itemName)
                        : l10n.normalFiftyFiftyConfirmedFor(wish.itemName),
                    type: AppToastType.info,
                  );
                },
              );
            },
          ),

          const SizedBox(height: AppSpacing.spacing16),

          SecondaryBannersRow(
            weaponPity: state.weaponPity,
            standardPity: state.standardPity,
            weaponBanner: currentWeaponBanner,
            onOpenWishes: onOpenWishes,
            onConfigureFatePoints: () => _showFatePointDialog(context, ref),
          ),

          if (state.nextTargetPlan != null) ...[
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

class _EmptyOverviewOnboarding extends StatelessWidget {
  final VoidCallback? onSyncFromGenshin;
  final VoidCallback? onImportUigf;
  final VoidCallback onCreateManual;

  const _EmptyOverviewOnboarding({
    this.onSyncFromGenshin,
    this.onImportUigf,
    required this.onCreateManual,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 580),
        padding: const EdgeInsets.all(AppSpacing.spacing32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.spacing16),
              decoration: BoxDecoration(
                color: context.appColors.goldAccentGlow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_awesome,
                color: context.appColors.goldAccent,
                size: 36,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing20),
            Text(
              l10n.welcomeToWishTracker,
              style: AppTypography.displayMedium.copyWith(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing8),
            Text(
              l10n.noAccountOnboarding,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing24),
            AppButton(
              label: l10n.importFromLocalGame,
              icon: const Icon(Icons.download),
              variant: AppButtonVariant.primary,
              isFullWidth: true,
              onPressed: onSyncFromGenshin,
            ),
            const SizedBox(height: AppSpacing.spacing16),
            AppButton(
              label: l10n.importExistingUigf,
              icon: const Icon(Icons.file_upload_outlined),
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
              onPressed: onImportUigf,
            ),
            const SizedBox(height: AppSpacing.spacing12),
            AppButton(
              label: l10n.createAccountManually,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              variant: AppButtonVariant.ghost,
              isFullWidth: true,
              onPressed: onCreateManual,
            ),
          ],
        ),
      ),
    );
  }
}
