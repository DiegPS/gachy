import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gachy/core/time/clock_provider.dart';
import 'package:gachy/app/app.dart';
import 'package:gachy/features/planner/providers/planner_provider.dart';
import 'package:gachy/features/overview/presentation/widgets/hero_pity_card.dart';
import 'package:gachy/features/overview/presentation/widgets/savings_summary_card.dart';
import 'package:gachy/features/overview/presentation/widgets/next_target_card.dart';
import 'package:gachy/features/overview/presentation/widgets/recent_five_stars_timeline.dart';
import 'package:gachy/features/overview/presentation/widgets/secondary_banners_row.dart';
import 'package:gachy/features/statistics/presentation/widgets/stats_summary_grid.dart';
import 'package:gachy/features/statistics/presentation/widgets/insights/extremes_of_fate_card.dart';
import 'package:gachy/features/statistics/presentation/widgets/insights/nemesis_and_favorites_row.dart';
import 'package:gachy/ui/components/app_banner_card.dart';
import 'package:gachy/ui/components/app_splash_backdrop.dart';
import 'package:gachy/data/database/database_provider.dart';

import 'support/fixture_repository_bundle.dart';

void main() {
  testWidgets('empty planner becomes a compact reserves action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
          nextTargetPlanProvider.overrideWith((ref) => null),
        ],
        child: const GachyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wish Reserves'), findsOneWidget);
    expect(find.text('No target configured'), findsOneWidget);
    expect(find.text('Set target'), findsOneWidget);
    expect(find.text('No Planner Target Set'), findsNothing);
    expect(find.byType(NextTargetCard), findsNothing);
    final hero = tester.getRect(find.byType(HeroPityCard));
    final savings = tester.getRect(find.byType(SavingsSummaryCard));
    final timeline = tester.getRect(find.byType(RecentFiveStarsTimeline));
    final weapon = tester.getRect(find.byType(AppBannerCard).first);
    final standard = tester.getRect(find.byType(AppBannerCard).last);
    expect(hero.bottom, savings.bottom);
    expect(timeline.top - hero.bottom, 16);
    expect(weapon.top, greaterThan(timeline.bottom));
    expect(weapon.top, standard.top);
    expect(weapon.bottom, standard.bottom);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overview remains stable at the minimum Windows size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
          nextTargetPlanProvider.overrideWith((ref) => null),
        ],
        child: const GachyApp(),
      ),
    );
    await tester.pumpAndSettle();

    final weapon = tester.getRect(find.byType(AppBannerCard).first);
    final standard = tester.getRect(find.byType(AppBannerCard).last);
    expect(standard.top, greaterThanOrEqualTo(weapon.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistics uses a balanced desktop bento', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
        ],
        child: const GachyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();

    expect(find.byType(StatsSummaryGrid), findsOneWidget);
    expect(find.byKey(const Key('statistics_summary_wide')), findsOneWidget);

    final hero = tester.getRect(find.byKey(const Key('statistics_total_hero')));
    final details = tester.getRect(
      find.byKey(const Key('statistics_summary_detail_grid')),
    );
    final topRow = tester.getRect(
      find.byKey(const Key('statistics_summary_top_row')),
    );
    final bottomRow = tester.getRect(
      find.byKey(const Key('statistics_summary_bottom_row')),
    );
    final average = tester.getRect(
      find.byKey(const Key('statistics_average_card')),
    );
    final median = tester.getRect(
      find.byKey(const Key('statistics_median_card')),
    );
    final fourStarRate = tester.getRect(
      find.byKey(const Key('statistics_four_star_rate_card')),
    );
    final earliest = tester.getRect(
      find.byKey(const Key('statistics_earliest_card')),
    );
    final latest = tester.getRect(
      find.byKey(const Key('statistics_latest_card')),
    );
    final distribution = tester.getRect(
      find.byKey(const Key('statistics_distribution_panel')),
    );
    final fiftyFifty = tester.getRect(
      find.byKey(const Key('statistics_fifty_fifty_panel')),
    );

    expect(hero.left, lessThan(details.left));
    expect(hero.top, details.top);
    expect(hero.bottom, details.bottom);
    expect(topRow.top, hero.top);
    expect(bottomRow.bottom, hero.bottom);
    expect(bottomRow.top - topRow.bottom, 16);
    expect(topRow.height, bottomRow.height);
    expect(average.bottom, topRow.bottom);
    expect(median.bottom, topRow.bottom);
    expect(fourStarRate.bottom, topRow.bottom);
    expect(earliest.bottom, hero.bottom);
    expect(latest.bottom, hero.bottom);
    expect(
      find.descendant(
        of: find.byType(NemesisAndFavoritesRow),
        matching: find.byType(AppSplashBackdrop),
      ),
      findsNWidgets(4),
    );
    expect(
      find.descendant(
        of: find.byType(ExtremesOfFateCard),
        matching: find.byType(AppSplashBackdrop),
      ),
      findsNWidgets(2),
    );
    expect(distribution.left, lessThan(fiftyFifty.left));
    expect(distribution.top, fiftyFifty.top);
    expect(distribution.bottom, fiftyFifty.bottom);
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistics bento adapts at the minimum Windows size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
        ],
        child: const GachyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('statistics_summary_medium')), findsOneWidget);
    expect(find.byKey(const Key('statistics_total_hero')), findsNothing);
    expect(find.byKey(const Key('statistics_total_metric')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gachy desktop shell loads and navigates through all screens', (
    WidgetTester tester,
  ) async {
    // 1920x1080 desktop canvas
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(
            createFixtureRepositoryBundle(),
          ),
          // The fixture expects the banners that were live on this date.
          currentTimeProvider.overrideWithValue(DateTime.utc(2026, 9, 12)),
        ],
        child: const GachyApp(),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Overview Screen
    expect(find.text('Wish Overview'), findsOneWidget);
    expect(find.text('Character Event Wish'), findsOneWidget);
    expect(find.text('Wish Reserves'), findsOneWidget);
    expect(find.text('Available Savings'), findsNothing);
    expect(find.text('Next Target Goal'), findsOneWidget);
    expect(find.text('Bloodsoaked Ruins  ·  Fractured Halo'), findsOneWidget);

    final heroRect = tester.getRect(find.byType(HeroPityCard));
    final savingsRect = tester.getRect(find.byType(SavingsSummaryCard));
    final timelineRect = tester.getRect(find.byType(RecentFiveStarsTimeline));
    final bannersRect = tester.getRect(find.byType(SecondaryBannersRow));
    final weaponRect = tester.getRect(find.byType(AppBannerCard).first);
    final standardRect = tester.getRect(find.byType(AppBannerCard).last);
    final targetRect = tester.getRect(find.byType(NextTargetCard));
    expect(heroRect.top, savingsRect.top);
    expect(heroRect.bottom, savingsRect.bottom);
    expect(timelineRect.top - heroRect.bottom, 16);
    expect(bannersRect.top, greaterThan(timelineRect.bottom));
    expect(weaponRect.top, standardRect.top);
    expect(weaponRect.bottom, standardRect.bottom);
    expect(targetRect.top, greaterThan(weaponRect.bottom));

    // 2. Navigate to Wish History
    await tester.tap(find.text('Wish History').first);
    await tester.pumpAndSettle();
    expect(find.text('Search items, weapons or banners…'), findsOneWidget);
    expect(find.text('All rarities'), findsOneWidget);
    expect(find.text('5★ only'), findsOneWidget);

    // 3. Navigate to Planner
    await tester.tap(find.text('Pull Planner'));
    await tester.pumpAndSettle();
    expect(find.text('Wish & Resource Planner'), findsOneWidget);
    expect(find.text('Immediate reserves'), findsOneWidget);
    expect(find.text('Sequential target queue'), findsOneWidget);

    // 4. Navigate to Statistics
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Wish Statistics & Analysis'), findsOneWidget);
    expect(find.text('5★ pity distribution'), findsOneWidget);
    expect(find.text('50/50 outcome rate'), findsOneWidget);

    // 5. Navigate to Data & Backup
    await tester.tap(find.text('Data & Backup'));
    await tester.pumpAndSettle();
    expect(find.text('Data & Backup Management'), findsOneWidget);
    expect(find.text('Local SQLite snapshots'), findsOneWidget);
    expect(find.text('Export UIGF 4.2'), findsOneWidget);
    expect(find.text('Export full archive'), findsOneWidget);
    expect(find.text('Restore Full Archive'), findsOneWidget);

    // 6. Navigate to Settings
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Application Settings'), findsOneWidget);
    expect(find.text('1. General'), findsOneWidget);
    expect(find.text('2. Appearance'), findsOneWidget);
    expect(find.text('Local-first privacy'), findsOneWidget);
  });
}
