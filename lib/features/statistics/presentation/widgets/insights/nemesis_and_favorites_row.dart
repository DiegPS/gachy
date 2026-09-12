import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/models/wish.dart';
import '../../../../../domain/games/game_id.dart';
import '../../../../../ui/tokens/app_tokens.dart';
import '../../../../../ui/components/app_bento_row.dart';
import '../../../../../ui/components/app_card.dart';
import '../../../../../ui/components/app_badge.dart';
import '../../../../../ui/components/app_splash_backdrop.dart';
import '../../../providers/curious_insights_provider.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../accounts/providers/account_provider.dart';

class NemesisAndFavoritesRow extends ConsumerWidget {
  final CuriousInsightsData data;

  const NemesisAndFavoritesRow({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameId =
        ref.watch(activeAccountProvider)?.gameId ?? GameId.genshinImpact;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isVeryWide = constraints.maxWidth >= 1400;
        final isMedium = constraints.maxWidth >= 700;

        final nemesisCard = _NemesisCard(nemesis: data.nemesis, gameId: gameId);
        final repeatedCharCard = _RepeatedCharCard(
          item: data.mostRepeatedFourStar,
          gameId: gameId,
        );
        final favoriteWeaponCard = _FavoriteFourStarWeaponCard(
          item: data.favoriteFourStarWeapon,
          gameId: gameId,
        );
        final kingOfThreeCard = _KingOfThreeStarCard(
          item: data.kingOfThreeStarWeapons,
          gameId: gameId,
        );

        if (isVeryWide) {
          return AppBentoRow(
            leftFlex: 1,
            rightFlex: 3,
            gap: AppSpacing.spacing16,
            left: nemesisCard,
            right: AppBentoRow(
              leftFlex: 1,
              rightFlex: 2,
              gap: AppSpacing.spacing16,
              left: repeatedCharCard,
              right: AppBentoRow(
                gap: AppSpacing.spacing16,
                left: favoriteWeaponCard,
                right: kingOfThreeCard,
              ),
            ),
          );
        } else if (isMedium) {
          return Column(
            children: [
              AppBentoRow(
                gap: AppSpacing.spacing16,
                left: nemesisCard,
                right: repeatedCharCard,
              ),
              const SizedBox(height: AppSpacing.spacing16),
              AppBentoRow(
                gap: AppSpacing.spacing16,
                left: favoriteWeaponCard,
                right: kingOfThreeCard,
              ),
            ],
          );
        } else {
          return Column(
            children: [
              nemesisCard,
              const SizedBox(height: AppSpacing.spacing16),
              repeatedCharCard,
              const SizedBox(height: AppSpacing.spacing16),
              favoriteWeaponCard,
              const SizedBox(height: AppSpacing.spacing16),
              kingOfThreeCard,
            ],
          );
        }
      },
    );
  }
}

class _NemesisCard extends StatelessWidget {
  final NemesisInfo? nemesis;
  final GameId gameId;

  const _NemesisCard({required this.nemesis, required this.gameId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InsightArtworkCard(
      gameId: gameId,
      itemName: nemesis?.itemName,
      itemType: WishItemType.character,
      rarity: 5,
      borderColor: context.appColors.danger.withOpacity(0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: context.appColors.dangerBg,
                        borderRadius: AppRadius.border6,
                        border: Border.all(
                          color: context.appColors.danger.withOpacity(0.4),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.heart_broken_outlined,
                        color: context.appColors.danger,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Expanded(
                      child: Text(
                        l10n.yourFiftyFiftyNemesis,
                        style: AppTypography.titleSmall.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppBadge(
                label: l10n.fiveStarSpook,
                variant: AppBadgeVariant.danger,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          if (nemesis != null) ...[
            Text(
              nemesis!.itemName,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.danger,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.nemesisLosses(nemesis!.count, nemesis!.percentageOfLosses),
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
                height: 1.35,
              ),
            ),
          ] else ...[
            Text(
              l10n.noNemesis,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.noNemesisExplanation,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RepeatedCharCard extends StatelessWidget {
  final MostRepeatedItem? item;
  final GameId gameId;

  const _RepeatedCharCard({required this.item, required this.gameId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InsightArtworkCard(
      gameId: gameId,
      itemName: item?.itemName,
      itemType: WishItemType.character,
      rarity: 4,
      borderColor: context.appColors.rarity4Border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: context.appColors.rarity4Bg,
                        borderRadius: AppRadius.border6,
                        border: Border.all(
                          color: context.appColors.rarity4Border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.people_alt_outlined,
                        color: context.appColors.rarity4,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Expanded(
                      child: Text(
                        l10n.unofficialC20,
                        style: AppTypography.titleSmall.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppBadge(
                label: l10n.fourStarTop,
                variant: AppBadgeVariant.rarity4,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          if (item != null) ...[
            Text(
              item!.itemName,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.rarity4,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              item!.copiesAboveC6 > 0
                  ? l10n.repeatedCharacterOverflow(
                      item!.count,
                      item!.copiesAboveC6,
                    )
                  : l10n.repeatedCharacterCount(item!.count),
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
                height: 1.35,
              ),
            ),
          ] else ...[
            Text(
              l10n.notCrownedYet,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.notEnoughFourStarCharacters,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KingOfThreeStarCard extends StatelessWidget {
  final MostRepeatedItem? item;
  final GameId gameId;

  const _KingOfThreeStarCard({required this.item, required this.gameId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InsightArtworkCard(
      gameId: gameId,
      itemName: item?.itemName,
      itemType: WishItemType.weapon,
      rarity: 3,
      borderColor: context.appColors.rarity3Border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: context.appColors.rarity3Bg,
                        borderRadius: AppRadius.border6,
                        border: Border.all(
                          color: context.appColors.rarity3Border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.recycling_outlined,
                        color: context.appColors.rarity3,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Expanded(
                      child: Text(
                        l10n.recyclingKing,
                        style: AppTypography.titleSmall.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppBadge(
                label: l10n.threeStarLeader,
                variant: AppBadgeVariant.rarity3,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          if (item != null) ...[
            Text(
              item!.itemName,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.rarity3,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.threeStarRefinements(item!.count, (item!.count / 5).floor()),
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
                height: 1.35,
              ),
            ),
          ] else ...[
            Text(
              l10n.pristineInventory,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.noThreeStarWeapons,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FavoriteFourStarWeaponCard extends StatelessWidget {
  final MostRepeatedItem? item;
  final GameId gameId;

  const _FavoriteFourStarWeaponCard({required this.item, required this.gameId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InsightArtworkCard(
      gameId: gameId,
      itemName: item?.itemName,
      itemType: WishItemType.weapon,
      rarity: 4,
      borderColor: context.appColors.rarity4Border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: context.appColors.rarity4Bg,
                        borderRadius: AppRadius.border6,
                        border: Border.all(
                          color: context.appColors.rarity4Border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.shield_outlined,
                        color: context.appColors.rarity4,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Expanded(
                      child: Text(
                        l10n.faithfulAlly,
                        style: AppTypography.titleSmall.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing8),
              AppBadge(
                label: l10n.fourStarWeapon,
                variant: AppBadgeVariant.rarity4,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),
          if (item != null) ...[
            Text(
              item!.itemName,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.rarity4,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              item!.count >= 5
                  ? l10n.fourStarWeaponRefinements(
                      item!.count,
                      (item!.count / 5).floor(),
                    )
                  : l10n.fourStarWeaponProgress(item!.count),
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
                height: 1.35,
              ),
            ),
          ] else ...[
            Text(
              l10n.notForgedYet,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.notEnoughFourStarWeapons,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InsightArtworkCard extends StatelessWidget {
  final String? itemName;
  final WishItemType itemType;
  final int rarity;
  final Color borderColor;
  final Widget child;
  final GameId gameId;

  const _InsightArtworkCard({
    required this.itemName,
    required this.itemType,
    required this.rarity,
    required this.borderColor,
    required this.child,
    required this.gameId,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedName = itemName?.trim();
    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: borderColor,
      child: resolvedName == null || resolvedName.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.spacing16),
              child: child,
            )
          : AppSplashBackdrop(
              gameId: gameId,
              key: ValueKey('insight-artwork-$resolvedName'),
              itemName: resolvedName,
              itemType: itemType,
              rarity: rarity,
              blendColor: context.appColors.surfaceCard,
              imageOpacity: itemType == WishItemType.character ? 0.5 : 0.62,
              borderRadius: AppRadius.border12,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.spacing16),
                child: child,
              ),
            ),
    );
  }
}
