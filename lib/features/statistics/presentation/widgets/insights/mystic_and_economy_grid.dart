import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../ui/tokens/app_tokens.dart';
import '../../../../../ui/components/app_bento_row.dart';
import '../../../../../ui/components/app_card.dart';
import '../../../../../ui/components/app_badge.dart';
import '../../../providers/curious_insights_provider.dart';
import '../../../../../core/formatting/app_date_time_formatter.dart';
import '../../../../../domain/games/game_id.dart';
import '../../../../../l10n/game_localizations.dart';

class MysticAndEconomyGrid extends StatelessWidget {
  final CuriousInsightsData data;
  final GameId gameId;

  const MysticAndEconomyGrid({
    super.key,
    required this.data,
    required this.gameId,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 960;

        final habitsCard = _MysticHabitsCard(habits: data.mysticHabits);
        final floodCard = _FloodDayCard(habits: data.mysticHabits);
        final economyCard = _EconomyCard(economy: data.economy, gameId: gameId);

        if (isWide) {
          return AppBentoRow(
            leftFlex: 1,
            rightFlex: 2,
            gap: AppSpacing.spacing16,
            left: habitsCard,
            right: AppBentoRow(
              gap: AppSpacing.spacing16,
              left: floodCard,
              right: economyCard,
            ),
          );
        } else {
          return Column(
            children: [
              habitsCard,
              const SizedBox(height: AppSpacing.spacing16),
              floodCard,
              const SizedBox(height: AppSpacing.spacing16),
              economyCard,
            ],
          );
        }
      },
    );
  }
}

class _MysticHabitsCard extends StatelessWidget {
  final MysticHabitsInfo habits;

  const _MysticHabitsCard({required this.habits});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hourSlot = switch (habits.peakHourSlot) {
      MysticHourSlot.none => l10n.hourSlotNoData,
      MysticHourSlot.overnight => l10n.hourSlotOvernight,
      MysticHourSlot.morning => l10n.hourSlotMorning,
      MysticHourSlot.afternoon => l10n.hourSlotAfternoon,
      MysticHourSlot.evening => l10n.hourSlotEvening,
    };
    final weekday = switch (habits.luckiestWeekday) {
      DateTime.monday => l10n.weekdayMonday,
      DateTime.tuesday => l10n.weekdayTuesday,
      DateTime.wednesday => l10n.weekdayWednesday,
      DateTime.thursday => l10n.weekdayThursday,
      DateTime.friday => l10n.weekdayFriday,
      DateTime.saturday => l10n.weekdaySaturday,
      DateTime.sunday => l10n.weekdaySunday,
      _ => l10n.weekdayUnknown,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InsightCardHeader(
            icon: Icons.schedule,
            color: context.appColors.info,
            background: context.appColors.infoBg,
            title: l10n.sacredHour,
            badge: l10n.mysticHabits,
            badgeVariant: AppBadgeVariant.neutral,
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Text(
            hourSlot,
            style: AppTypography.titleMedium.copyWith(
              color: context.appColors.info,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            l10n.mysticHabitSummary(habits.peakHourPercentage, weekday),
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloodDayCard extends StatelessWidget {
  final MysticHabitsInfo habits;

  const _FloodDayCard({required this.habits});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = AppDateTimeFormatter.of(context);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InsightCardHeader(
            icon: Icons.cyclone,
            color: context.appColors.warning,
            background: context.appColors.warningBg,
            title: l10n.floodDay,
            badge: l10n.recordSession,
            badgeVariant: AppBadgeVariant.warning,
          ),
          const SizedBox(height: AppSpacing.spacing16),
          if (habits.floodDay != null) ...[
            Text(
              dateFormat.calendarDate(habits.floodDay!),
              style: AppTypography.titleMedium.copyWith(
                color: context.appColors.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.floodDaySummary(habits.floodDayCount),
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
                height: 1.35,
              ),
            ),
          ] else ...[
            Text(
              l10n.noMassiveSession,
              style: AppTypography.titleMedium.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              l10n.noGroupedWishes,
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

class _EconomyCard extends StatelessWidget {
  final PrimogemEconomyInfo economy;
  final GameId gameId;

  const _EconomyCard({required this.economy, required this.gameId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numberFormat = NumberFormat('#,###');
    final currency = localizedCurrencyName(l10n, gameId);
    final monthlyPass = localizedMonthlyPassName(l10n, gameId);
    final totalLabel = gameId == GameId.genshinImpact
        ? l10n.primogemsTotal(numberFormat.format(economy.totalPrimogems))
        : l10n.gameCurrencyTotal(
            numberFormat.format(economy.totalPrimogems),
            currency,
          );
    final economySummary = gameId == GameId.genshinImpact
        ? (economy.totalPromotionalFiveStars > 0
              ? l10n.economyWithPromotional(
                  economy.welkinMoonEquivalent,
                  numberFormat.format(economy.avgPromotionalCostPrimogems),
                  economy.avgPromotionalPulls,
                )
              : l10n.economyWithoutPromotional(economy.welkinMoonEquivalent))
        : (economy.totalPromotionalFiveStars > 0
              ? l10n.economyWithMonthlyPass(
                  economy.welkinMoonEquivalent,
                  monthlyPass,
                  numberFormat.format(economy.avgPromotionalCostPrimogems),
                  currency,
                  economy.avgPromotionalPulls,
                )
              : l10n.economyWithoutMonthlyPass(
                  economy.welkinMoonEquivalent,
                  monthlyPass,
                ));

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InsightCardHeader(
            icon: Icons.account_balance_wallet_outlined,
            color: context.appColors.goldAccent,
            background: context.appColors.goldAccentGlow,
            title: localizedWalletTitle(l10n, gameId),
            badge: l10n.realEconomy,
            badgeVariant: AppBadgeVariant.gold,
          ),
          const SizedBox(height: AppSpacing.spacing16),
          Text(
            totalLabel,
            style: AppTypography.titleMedium.copyWith(
              color: context.appColors.goldAccentLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            economySummary,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCardHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String badge;
  final AppBadgeVariant badgeVariant;

  const _InsightCardHeader({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.badge,
    required this.badgeVariant,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppRadius.border6,
                border: Border.all(color: color.withOpacity(0.4)),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: AppSpacing.spacing8),
            Expanded(
              child: Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing6),
        AppBadge(label: badge, variant: badgeVariant),
      ],
    );
  }
}
