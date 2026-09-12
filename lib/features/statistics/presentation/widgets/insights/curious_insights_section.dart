import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../ui/tokens/app_tokens.dart';
import '../../../../../ui/components/app_card.dart';
import '../../../providers/curious_insights_provider.dart';
import 'player_luck_title_banner.dart';
import 'nemesis_and_favorites_row.dart';
import 'extremes_of_fate_card.dart';
import 'mystic_and_economy_grid.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../l10n/game_localizations.dart';
import '../../../../accounts/providers/account_provider.dart';
import '../../../../../domain/games/game_id.dart';

class CuriousInsightsSection extends ConsumerWidget {
  const CuriousInsightsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(curiousInsightsProvider);
    final l10n = AppLocalizations.of(context);
    final gameId =
        ref.watch(activeAccountProvider)?.gameId ?? GameId.genshinImpact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          children: [
            Icon(
              Icons.auto_awesome,
              size: 20,
              color: context.appColors.goldAccent,
            ),
            const SizedBox(width: AppSpacing.spacing8),
            Text(
              localizedChroniclesTitle(l10n, gameId),
              style: AppTypography.titleMedium.copyWith(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing4),
        Text(
          localizedChroniclesSubtitle(l10n, gameId),
          style: AppTypography.bodySmall.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing16),

        if (!insights.hasEnoughData)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.spacing24),
            child: Row(
              children: [
                Icon(
                  Icons.stars_outlined,
                  size: 32,
                  color: context.appColors.goldAccentLight,
                ),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tooFewWishes,
                        style: AppTypography.titleSmall.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacing4),
                      Text(
                        l10n.unlockInsightsExplanation,
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else ...[
          // 1. Hero Player Luck Title & Badges
          PlayerLuckTitleBanner(data: insights, gameId: gameId),

          const SizedBox(height: AppSpacing.spacing16),

          // 2. Nemesis & Favorites
          NemesisAndFavoritesRow(data: insights),

          const SizedBox(height: AppSpacing.spacing16),

          // 3. Extremes of Fate (Duel)
          ExtremesOfFateCard(extremes: insights.extremes),

          const SizedBox(height: AppSpacing.spacing16),

          // 4. Mystic Habits & Economy
          MysticAndEconomyGrid(data: insights, gameId: gameId),
        ],
      ],
    );
  }
}
