import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/models/wish.dart';
import '../../../../../domain/games/game_id.dart';
import '../../../../../ui/tokens/app_tokens.dart';
import '../../../../../ui/components/app_bento_row.dart';
import '../../../../../ui/components/app_card.dart';
import '../../../../../ui/components/app_badge.dart';
import '../../../../../ui/components/app_splash_backdrop.dart';
import '../../../providers/curious_insights_provider.dart';
import '../../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../accounts/providers/account_provider.dart';
import '../../../../../l10n/generated/app_localizations.dart';

class ExtremesOfFateCard extends ConsumerWidget {
  final ExtremesOfFate extremes;

  const ExtremesOfFateCard({super.key, required this.extremes});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(activeAccountProvider);
    final dateFormat = AppDateTimeFormatter.of(context);
    final luckiest = extremes.luckiest;
    final hardest = extremes.hardest;
    final l10n = AppLocalizations.of(context);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.compare_arrows,
                      size: 18,
                      color: context.appColors.goldAccent,
                    ),
                    const SizedBox(width: AppSpacing.spacing8),
                    Expanded(
                      child: Text(
                        l10n.extremesOfFate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing12),
              AppBadge(label: l10n.pityRecords, variant: AppBadgeVariant.gold),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing16),

          if (luckiest == null || hardest == null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.spacing24),
              alignment: Alignment.center,
              child: Text(
                l10n.extremesNeedTwo,
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ),
          ] else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;

                final blessedCard = _DuelItemCard(
                  title: l10n.luckiestPull,
                  badgeLabel: l10n.maximumFortune,
                  badgeVariant: AppBadgeVariant.success,
                  item: luckiest,
                  icon: Icons.auto_awesome,
                  accentColor: context.appColors.success,
                  dateFormat: dateFormat,
                  server: account?.server,
                  uid: account?.uid,
                  gameId: account?.gameId,
                );

                final resistanceCard = _DuelItemCard(
                  title: l10n.hardestPull,
                  badgeLabel: l10n.testOfPatience,
                  badgeVariant: AppBadgeVariant.warning,
                  item: hardest,
                  icon: Icons.shield_outlined,
                  accentColor: context.appColors.warning,
                  dateFormat: dateFormat,
                  server: account?.server,
                  uid: account?.uid,
                  gameId: account?.gameId,
                );

                if (isWide) {
                  return AppBentoRow(
                    gap: AppSpacing.spacing16,
                    left: blessedCard,
                    right: resistanceCard,
                  );
                } else {
                  return Column(
                    children: [
                      blessedCard,
                      const SizedBox(height: AppSpacing.spacing12),
                      resistanceCard,
                    ],
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _DuelItemCard extends StatelessWidget {
  final String title;
  final String badgeLabel;
  final AppBadgeVariant badgeVariant;
  final ExtremePullInfo item;
  final IconData icon;
  final Color accentColor;
  final AppDateTimeFormatter dateFormat;
  final String? server;
  final String? uid;
  final GameId? gameId;

  const _DuelItemCard({
    required this.title,
    required this.badgeLabel,
    required this.badgeVariant,
    required this.item,
    required this.icon,
    required this.accentColor,
    required this.dateFormat,
    this.server,
    this.uid,
    this.gameId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadius.border8,
        border: Border.all(color: accentColor.withOpacity(0.35), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: AppSplashBackdrop(
        gameId: gameId ?? GameId.genshinImpact,
        key: ValueKey('extreme-artwork-${item.itemName}'),
        itemName: item.itemName,
        itemType: WishItemType.character,
        rarity: 5,
        blendColor: context.appColors.surface,
        imageOpacity: 0.52,
        borderRadius: AppRadius.border8,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(icon, size: 16, color: accentColor),
                        const SizedBox(width: AppSpacing.spacing6),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelMedium.copyWith(
                              color: context.appColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  AppBadge(label: badgeLabel, variant: badgeVariant),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing12),
              Text(
                item.itemName,
                style: AppTypography.titleMedium.copyWith(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.spacing4),
              Row(
                children: [
                  Text(
                    AppLocalizations.of(context).pityValue(item.pity),
                    style: AppTypography.titleLarge.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).primogemCost(
                        NumberFormat('#,###').format(item.costPrimogems),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing8),
              Text(
                '${item.bannerName} • ${dateFormat.serverDate(item.time, server: server, uid: uid)}',
                style: AppTypography.labelSmall.copyWith(
                  color: context.appColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
