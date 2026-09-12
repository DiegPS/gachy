import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/banner_type.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../../domain/models/wish.dart';
import '../../../data/reference/server_time_helper.dart';
import '../../../core/formatting/app_date_time_formatter.dart';
import '../../../ui/tokens/app_tokens.dart';
import '../../../ui/components/app_section_header.dart';
import '../../../ui/components/app_segmented_control.dart';
import '../../../ui/components/app_search_field.dart';
import '../../../ui/components/app_chip.dart';
import '../../../ui/components/app_button.dart';
import '../../../ui/components/app_badge.dart';
import '../../../ui/components/app_table.dart';
import '../../../ui/components/app_empty_state.dart';
import '../../../ui/components/app_context_menu.dart';
import '../../../ui/components/app_toast.dart';
import '../../../ui/components/app_item_avatar.dart';
import '../providers/wish_history_provider.dart';
import '../../accounts/providers/account_provider.dart';
import 'widgets/five_star_detail_dialog.dart';
import 'widgets/manual_wish_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';

class WishHistoryScreen extends ConsumerStatefulWidget {
  final VoidCallback? onOpenImport;
  final VoidCallback? onSyncFromGenshin;

  const WishHistoryScreen({
    super.key,
    this.onOpenImport,
    this.onSyncFromGenshin,
  });

  @override
  ConsumerState<WishHistoryScreen> createState() => _WishHistoryScreenState();
}

class _WishHistoryScreenState extends ConsumerState<WishHistoryScreen> {
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _showContextMenu(
    BuildContext context,
    Offset position,
    int index,
    Wish wish,
  ) {
    final l10n = AppLocalizations.of(context);
    AppContextMenu.show(
      context: context,
      position: position,
      items: [
        AppContextMenuItem(
          label: l10n.inspectFiveStarDetails,
          icon: Icons.visibility_outlined,
          onTap: () => _showFiveStarDetails(context, wish),
        ),
        AppContextMenuItem(
          label: l10n.copyItemName,
          icon: Icons.copy_outlined,
          onTap: () {
            Clipboard.setData(ClipboardData(text: wish.itemName));
            AppToast.show(
              context,
              message: l10n.copiedItemToClipboard(wish.itemName),
              type: AppToastType.info,
            );
          },
        ),
        AppContextMenuItem(
          label: l10n.deleteRecord,
          icon: Icons.delete_outline,
          isDestructive: true,
          onTap: () async {
            final deleted = await ref
                .read(wishHistoryProvider.notifier)
                .deleteWish(index);
            if (deleted != null && mounted) {
              AppToast.show(
                context,
                message: l10n.wishDeleted(deleted.itemName),
                actionLabel: l10n.undo,
                onAction: () {
                  ref.read(wishHistoryProvider.notifier).undoDelete();
                },
              );
            }
          },
        ),
      ],
    );
  }

  Future<void> _showFiveStarDetails(BuildContext context, Wish wish) {
    final l10n = AppLocalizations.of(context);
    final account = ref.read(activeAccountProvider);
    return FiveStarDetailDialog.show(
      context,
      wish,
      server: account?.server,
      uid: account?.uid,
      onAcquisitionContextChanged: (acquisitionContext) async {
        await ref
            .read(wishHistoryProvider.notifier)
            .setAcquisitionContext(wish, acquisitionContext);
        if (!mounted) return;
        AppToast.show(
          context,
          message:
              acquisitionContext == AcquisitionContext.nonGuaranteedFeatured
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
              if (!mounted) return;
              AppToast.show(
                context,
                message: resolution == RadianceResolution.confirmed
                    ? l10n.radianceConfirmedFor(wish.itemName)
                    : l10n.normalFiftyFiftyConfirmedFor(wish.itemName),
                type: AppToastType.info,
              );
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(wishHistoryProvider);
    final notifier = ref.read(wishHistoryProvider.notifier);
    final activeAccount = ref.watch(activeAccountProvider);
    final gameProfile = HoyoGameProfile.forGame(
      activeAccount?.gameId ?? HoyoGameProfile.genshin.gameId,
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () {
          _searchFocusNode.requestFocus();
        },
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section Header
            AppSectionHeader(
              title: gameProfile.gameId == HoyoGameProfile.genshin.gameId
                  ? l10n.wishHistory
                  : gameProfile.historyName,
              subtitle: l10n.wishHistorySubtitle,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: l10n.manualEntry,
                    icon: const Icon(Icons.add),
                    variant: AppButtonVariant.secondary,
                    onPressed: () => ManualWishDialog.show(context),
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  if (widget.onOpenImport != null)
                    AppButton(
                      label: l10n.importEllipsis,
                      icon: const Icon(Icons.file_download_outlined),
                      variant: AppButtonVariant.secondary,
                      onPressed: widget.onOpenImport,
                    ),
                  if (widget.onSyncFromGenshin != null) ...[
                    const SizedBox(width: AppSpacing.spacing8),
                    AppButton(
                      label:
                          gameProfile.gameId == HoyoGameProfile.genshin.gameId
                          ? l10n.syncFromGenshin
                          : l10n.syncFromGame(gameProfile.displayName),
                      icon: const Icon(Icons.download),
                      variant: AppButtonVariant.primary,
                      onPressed: widget.onSyncFromGenshin,
                    ),
                  ],
                ],
              ),
            ),

            // Banner Switcher Tabs
            Row(
              children: [
                AppSegmentedControl<BannerType?>(
                  selectedValue: state.filters.selectedBanner,
                  items: [
                    for (final banner in gameProfile.visibleBannerTypes)
                      SegmentItem(
                        value: banner,
                        label: _localizedBannerName(l10n, banner),
                        icon: Icon(
                          banner == gameProfile.primaryBannerType
                              ? Icons.person
                              : banner == gameProfile.secondaryBannerType
                              ? Icons.shield
                              : Icons.stars,
                        ),
                      ),
                    SegmentItem(
                      value: null,
                      label: l10n.allWishes,
                      icon: Icon(Icons.all_inclusive),
                    ),
                  ],
                  onValueChanged: (banner) {
                    notifier.setBannerFilter(banner);
                  },
                ),
                const Spacer(),
                // Search field with debounce
                AppSearchField(
                  hintText: l10n.searchWishHistoryHint,
                  shortcutHint: 'Ctrl+F',
                  focusNode: _searchFocusNode,
                  onChanged: (query) {
                    notifier.setSearchQuery(query);
                  },
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.spacing16),

            // Filters row (5-star only, 4-star, 3-star chips, records count)
            Row(
              children: [
                AppChip(
                  label: l10n.allRarities,
                  isSelected: state.filters.selectedRarity == null,
                  onSelected: (_) => notifier.setRarityFilter(null),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppChip(
                  label: l10n.fiveStarOnly,
                  leading: Icon(
                    Icons.star,
                    size: 12,
                    color: context.appColors.rarity5,
                  ),
                  isSelected: state.filters.selectedRarity == 5,
                  onSelected: (_) => notifier.setRarityFilter(
                    state.filters.selectedRarity == 5 ? null : 5,
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppChip(
                  label: l10n.fourStarOnly,
                  leading: Icon(
                    Icons.star,
                    size: 12,
                    color: context.appColors.rarity4,
                  ),
                  isSelected: state.filters.selectedRarity == 4,
                  onSelected: (_) => notifier.setRarityFilter(
                    state.filters.selectedRarity == 4 ? null : 4,
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                AppChip(
                  label: l10n.threeStarOnly,
                  leading: Icon(
                    Icons.star,
                    size: 12,
                    color: context.appColors.rarity3,
                  ),
                  isSelected: state.filters.selectedRarity == 3,
                  onSelected: (_) => notifier.setRarityFilter(
                    state.filters.selectedRarity == 3 ? null : 3,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.showingWishes(state.wishes.length, state.totalCount),
                  style: AppTypography.labelMedium.copyWith(
                    color: context.appColors.textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.spacing16),

            // Table Content or Empty State
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.errorMessage != null && state.wishes.isEmpty
                  ? AppEmptyState(
                      title: l10n.historyLoadFailed,
                      description: state.errorMessage!,
                      actionLabel: l10n.retry,
                      onAction: notifier.loadWishes,
                    )
                  : state.wishes.isEmpty
                  ? AppEmptyState(
                      title: l10n.noWishesFound,
                      description: state.filters.searchQuery.isNotEmpty
                          ? l10n.noWishSearchMatches(state.filters.searchQuery)
                          : l10n.noWishesInBanner,
                      actionLabel: l10n.importData,
                      onAction: widget.onOpenImport,
                    )
                  : AppTable(
                      columns: [
                        AppTableColumn(
                          title: l10n.dateServer,
                          width: 160,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.itemName,
                          width: 200,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.rarity,
                          width: 80,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.type,
                          width: 100,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.fiveStarPity,
                          width: 90,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.fourStarPity,
                          width: 90,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.banner,
                          width: 170,
                          isSortable: true,
                        ),
                        AppTableColumn(
                          title: l10n.resultGuarantee,
                          isSortable: false,
                        ),
                      ],
                      itemCount: state.wishes.length,
                      selectedIndices: state.selectedIndices,
                      sortColumnIndex: state.filters.sortColumnIndex,
                      isSortAscending: state.filters.isSortAscending,
                      onSort: (colIdx) => notifier.setSorting(colIdx),
                      onLoadMore: notifier.loadMore,
                      isLoadingMore: state.isLoadingMore,
                      onRowTap: (index) {
                        final wish = state.wishes[index];
                        if (wish.rarity == 5) {
                          _showFiveStarDetails(context, wish);
                        } else {
                          notifier.toggleSelection(index);
                        }
                      },
                      onRowSecondaryTap: (index, pos) {
                        _showContextMenu(
                          context,
                          pos,
                          index,
                          state.wishes[index],
                        );
                      },
                      rowBuilder: (context, index, isHovered, isSelected) {
                        final wish = state.wishes[index];
                        return _buildTableRowContent(
                          wish,
                          server: activeAccount?.server,
                          uid: activeAccount?.uid,
                          isFiveStarOnly: state.filters.selectedRarity == 5,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableRowContent(
    Wish wish, {
    String? server,
    String? uid,
    bool isFiveStarOnly = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final serverTime = ServerTimeHelper.utcToServerTime(
      wish.time,
      server: server,
      uid: uid,
    );
    final formatter = AppDateTimeFormatter.of(context);
    Color nameColor = context.appColors.textPrimary;
    if (wish.rarity == 5) {
      nameColor = context.appColors.goldAccentLight;
    } else if (wish.rarity == 4) {
      nameColor = context.appColors.rarity4;
    }

    return Row(
      children: [
        // Date
        SizedBox(
          width: 160,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatter.serverDate(wish.time, server: server, uid: uid),
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${TimeOfDay.fromDateTime(serverTime).format(context)} · ${l10n.serverTime}',
                style: AppTypography.labelSmall.copyWith(
                  color: context.appColors.textMuted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),

        // Item Name
        SizedBox(
          width: 200,
          child: Row(
            children: [
              AppItemAvatar(
                gameId: wish.gameId,
                canonicalItemId:
                    wish.resolvedIdentity?.canonicalItemId ?? wish.itemId,
                itemName: wish.itemName,
                rarity: wish.rarity,
                itemType: wish.itemType,
                size: AppItemAvatarSize.micro,
              ),
              const SizedBox(width: AppSpacing.spacing8),
              if (wish.rarity == 5)
                Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.star,
                    size: 13,
                    color: context.appColors.goldAccent,
                  ),
                ),
              Expanded(
                child: Text(
                  wish.itemName,
                  style: AppTypography.titleSmall.copyWith(
                    color: nameColor,
                    fontWeight: wish.rarity == 5
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // Rarity Badge
        SizedBox(
          width: 80,
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppBadge.rarity(wish.rarity),
          ),
        ),

        // Item Type (Character / Weapon)
        SizedBox(
          width: 100,
          child: Text(
            wish.itemType == WishItemType.character
                ? l10n.character
                : l10n.weapon,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ),

        // 5★ Pity Count
        SizedBox(
          width: 90,
          child: Text(
            '${wish.pity}',
            style: AppTypography.numberTable.copyWith(
              color: wish.rarity == 5
                  ? context.appColors.goldAccentLight
                  : context.appColors.textPrimary,
              fontWeight: wish.rarity == 5 ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),

        // 4★ Pity Count
        SizedBox(
          width: 90,
          child: Text(
            wish.fourStarPity != null ? '${wish.fourStarPity}' : '-',
            style: AppTypography.numberTable.copyWith(
              color: wish.rarity == 4
                  ? context.appColors.rarity4
                  : context.appColors.textMuted,
              fontWeight: wish.rarity == 4 ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),

        // Banner Name
        SizedBox(
          width: 170,
          child: Text(
            wish.bannerName ?? _localizedBannerName(l10n, wish.bannerType),
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // Pull Result / Guarantee Tag
        Expanded(
          child: wish.rarity == 5
              ? Row(
                  children: [
                    AppBadge.wishOutcome(
                      context,
                      wish.result,
                      featuredStatus: wish.featuredStatus,
                      acquisitionContext: wish.acquisitionContext,
                      bannerType: wish.bannerType,
                      isDetailedMode: isFiveStarOnly,
                      radianceResolution: wish.radianceResolution,
                      radianceReviewSuggested: wish.radianceReviewSuggested,
                    ),
                    if (wish.previousFiveStarName != null) ...[
                      const SizedBox(width: AppSpacing.spacing8),
                      Text(
                        l10n.afterPreviousFiveStar(wish.previousFiveStarName!),
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                )
              : Text(
                  '-',
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textMuted,
                  ),
                ),
        ),
      ],
    );
  }

  String _localizedBannerName(AppLocalizations l10n, BannerType type) =>
      switch (type) {
        BannerType.characterEvent => l10n.characterEvent,
        BannerType.weaponEvent => l10n.weaponEvent,
        BannerType.standard => l10n.standardWish,
        BannerType.chronicled => l10n.chronicledBannerShort,
        BannerType.beginner => l10n.beginnerWish,
        _ => type.displayName,
      };
}
