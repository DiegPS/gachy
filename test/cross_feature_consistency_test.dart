import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wish_tracker/app/app.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/planner_target.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/resource_calculator.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';
import 'package:wish_tracker/domain/services/guarantee_calculator.dart';
import 'package:wish_tracker/domain/services/planner_engine.dart';
import 'package:wish_tracker/features/accounts/providers/account_provider.dart';
import 'package:wish_tracker/features/overview/providers/overview_provider.dart';
import 'package:wish_tracker/features/planner/providers/planner_provider.dart';
import 'package:wish_tracker/features/resources/providers/resource_provider.dart';
import 'package:wish_tracker/features/statistics/providers/statistics_provider.dart';
import 'package:wish_tracker/features/statistics/presentation/widgets/pity_distribution_chart.dart';
import 'package:wish_tracker/features/wishes/providers/wish_history_provider.dart';
import 'package:wish_tracker/data/database/database_provider.dart';

import 'support/fixture_repository_bundle.dart';

import 'package:wish_tracker/l10n/generated/app_localizations.dart';

void main() {
  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        repositoryOverridesProvider.overrideWithValue(
          createFixtureRepositoryBundle(),
        ),
      ],
    );
    container.listen(resourcesProvider, (prev, next) {});
    container.listen(allWishesForAccountProvider, (prev, next) {});
    container.listen(plannerTargetsProvider, (prev, next) {});
    return container;
  }

  group(
    'Cross-Feature Consistency Tests (Phase 1.5 Architecture Verification)',
    () {
      test('Pure ResourceCalculator: 12,840 primos + 14 fates = exactly 94 executable wishes', () {
        const calc = ResourceCalculator();
        const raw = ResourceState(
          primogems: 12840,
          intertwinedFates: 14,
          starglitter: 38,
          genesisCrystals: 300,
          acquaintFates: 5,
        );

        final summary = calc.calculateSummary(raw);

        // 12,840 ~/ 160 = 80 wishes
        expect(summary.primogemsAsWishes, 80);
        // 12,840 % 160 = 40 remainder primogems
        expect(summary.primogemRemainder, 40);
        expect(summary.primogemsExactWishes, closeTo(80.25, 0.001));

        // Executable wishes = 80 + 14 = 94 (NOT 95!)
        expect(summary.executableWishes, 94);

        // Starglitter: 38 ~/ 5 = 7 additional fates, remainder 3
        expect(summary.potentialStarglitterWishes, 7);
        expect(summary.starglitterRemainder, 3);
        expect(summary.potentialWishesWithStarglitter, 101);

        // Starglitter should only be counted if explicitly configured
        final summaryWithStarglitter = calc.calculateSummary(
          raw,
          countStarglitter: true,
        );
        expect(summaryWithStarglitter.executableWishes, 101);
      });

      test('Single Source of Truth: Overview, Planner, and NextTarget share identical 94 wishes', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        // Wait for async stream initialization
        await container.read(resourcesProvider.future);
        await container.read(allWishesForAccountProvider.future);
        await container.read(plannerTargetsProvider.future);

        final resourceSummary = container.read(resourceSummaryProvider);
        final overview = container.read(overviewProvider);
        final simulation = container.read(plannerSimulationProvider);
        final nextTargetPlan = container.read(nextTargetPlanProvider);

        // 1. ResourceSummary says 94
        expect(resourceSummary.executableWishes, 94);

        // 2. OverviewState resource summary says 94
        expect(overview.resources.executableWishes, 94);

        // 3. Planner simulation immediate reserves uses 94
        expect(simulation!.totalCurrentWishes, 94);

        // 4. NextTargetPlan belongs to Columbina and shares the same planner engine output
        expect(nextTargetPlan, isNotNull);
        expect(nextTargetPlan!.target.name, 'Columbina');
        expect(overview.nextTargetPlan!.target.name, 'Columbina');
        expect(
          overview.nextTargetPlan!.pullsNeeded.worstCase,
          simulation.targetResults.first.pullsNeeded.worstCase,
        );
      });

      test('Cross-feature Pity Consistency: Wish history yielding 63 pity propagates everywhere', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(allWishesForAccountProvider.future);
        await container.read(plannerTargetsProvider.future);

        const pityCalc = PityCalculator();
        final allWishes = container.read(allWishesForAccountProvider).value!;
        final charWishesAsc =
            allWishes
                .where(
                  (w) =>
                      w.bannerType == BannerType.characterEvent ||
                      w.gachaType == '301' ||
                      w.gachaType == '400',
                )
                .toList()
              ..sort((a, b) => a.time.compareTo(b.time));

        final directPity = pityCalc.calculatePityChain(
          wishesChronologicalAscending: charWishesAsc,
          bannerType: BannerType.characterEvent,
        );

        final charPity = container.read(characterPityProvider);
        final overview = container.read(overviewProvider);

        // 1. PityCalculator calculated 63
        expect(directPity.currentPity, 63);

        // 2. characterPityProvider reflects 63
        expect(charPity.currentPity, 63);

        // 3. Overview character pity reflects 63
        expect(overview.characterPity.currentPity, 63);

        // 4. Pulls to hard pity: 90 - 63 = 27
        expect(charPity.pullsToHardPity, 27);
        expect(overview.characterPity.pullsToHardPity, 27);

        // 5. Pulls to soft pity: 74 - 63 = 11
        expect(charPity.pullsToSoftPity, 11);
        expect(overview.characterPity.pullsToSoftPity, 11);

        // 6. 4-star pity: exactly 6
        expect(charPity.fourStarPity, 6);
      });

      test('Guarantee Consistency: off-banner 5★ yields guaranteed in calculator, overview, and planner', () {
        const guaranteeCalc = GuaranteeCalculator();
        const plannerEngine = PlannerEngine();

        final now = DateTime(2026, 9, 1);
        // History where last 5★ was off-banner Mona
        final wishes = [
          Wish(
            id: 'w_mona',
            accountId: 'test_acc',
            time: now,
            itemName: 'Mona',
            itemType: WishItemType.character,
            rarity: 5,
            gachaType: '301',
            bannerType: BannerType.characterEvent,
            source: WishSource.automatic,
            pity: 76,
            result: WishResult.offBanner,
            createdAt: now,
          ),
        ];

        final state = guaranteeCalc.determineGuaranteeState(
          wishesChronologicalAscending: wishes,
          bannerType: BannerType.characterEvent,
        );

        expect(state, GuaranteeState.guaranteed);

        // Planner with guaranteed status requires exactly (90 - pity) pulls in worst case
        final target = PlannerTarget(
          id: 'target_test',
          accountId: 'test_acc',
          name: 'Columbina',
          itemType: WishItemType.character,
          desiredState: 'C0',
          priority: TargetPriority.hardLock,
          estimatedDate: now.add(const Duration(days: 30)),
        );

        final pullsAtZeroPity = plannerEngine.calculatePullsForTarget(
          target: target,
          currentPity: 0,
          guaranteeState: state,
        );
        expect(pullsAtZeroPity.worstCase, 90);

        final pullsAt63Pity = plannerEngine.calculatePullsForTarget(
          target: target,
          currentPity: 63,
          guaranteeState: state,
        );
        expect(pullsAt63Pity.worstCase, 27);
      });

      test('Reactivity: Runtime resource modification instantly propagates to Overview and Planner', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(resourcesProvider.future);
        await container.read(allWishesForAccountProvider.future);
        await container.read(plannerTargetsProvider.future);

        expect(container.read(resourceSummaryProvider).executableWishes, 94);
        final initialSimulation = container.read(plannerSimulationProvider)!;
        expect(initialSimulation.totalCurrentWishes, 94);
        final initialStats = container.read(statisticsProvider);

        // Update resources in repository (e.g. user set primos to 0)
        final repo = container.read(resourceRepositoryProvider);
        await repo.saveResources(
          'acc_america_main',
          const ResourceState(
            primogems: 0,
            intertwinedFates: 14,
            starglitter: 38,
          ),
        );

        // Wait for stream event to propagate
        await Future.delayed(const Duration(milliseconds: 50));

        // Both Overview and Planner simulation update immediately
        expect(container.read(resourceSummaryProvider).executableWishes, 14);
        expect(container.read(overviewProvider).resources.executableWishes, 14);
        expect(
          container.read(plannerSimulationProvider)!.totalCurrentWishes,
          14,
        );

        // Requirement 19: Statistics MUST NOT change when resources change
        final postStats = container.read(statisticsProvider);
        expect(postStats.totalWishes, initialStats.totalWishes);
        expect(postStats.averageFiveStarPity, initialStats.averageFiveStarPity);
        expect(postStats.fiftyFiftyWins, initialStats.fiftyFiftyWins);
      });

      test('Reactivity: Wish insertion immediately updates Pity, Statistics, and Overview', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(allWishesForAccountProvider.future);
        await container.read(plannerTargetsProvider.future);

        final initialPity = container.read(characterPityProvider).currentPity;
        expect(initialPity, 63);

        final initialStats = container.read(statisticsProvider);
        final initialTotalWishes = initialStats.totalWishes;

        // Insert a new 3★ pull into the wish repository
        final wishRepo = container.read(wishRepositoryProvider);
        final newWish = Wish(
          id: 'new_test_pull_1',
          accountId: 'acc_america_main',
          time: DateTime.now(),
          itemName: 'Cool Steel',
          itemType: WishItemType.weapon,
          rarity: 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.manual,
          pity: 0,
          createdAt: DateTime.now(),
        );

        await wishRepo.insertWish(newWish);

        // Wait for stream to emit
        await Future.delayed(const Duration(milliseconds: 50));

        // Pity increased from 63 to 64
        expect(container.read(characterPityProvider).currentPity, 64);
        expect(container.read(overviewProvider).characterPity.currentPity, 64);
        expect(container.read(characterPityProvider).pullsToHardPity, 26);

        // Statistics updated
        expect(
          container.read(statisticsProvider).totalWishes,
          initialTotalWishes + 1,
        );
      });

      test('Reactivity: Wish deletion (e.g. deleting Mona) updates Recent 5★ timeline and Statistics without reload', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(allWishesForAccountProvider.future);
        await container.read(plannerTargetsProvider.future);

        // Verify Mona is initially in recent 5★
        final initialRecent = container.read(recentFiveStarsProvider);
        expect(initialRecent.length, 4);
        expect(initialRecent.any((w) => w.itemName == 'Mona'), isTrue);

        final initialStats = container.read(statisticsProvider);
        expect(initialStats.totalFiveStars, 4);

        // Delete Mona from repository (id: 'w_5star_1')
        final wishRepo = container.read(wishRepositoryProvider);
        await wishRepo.deleteWish('w_5star_1');

        // Wait for stream to emit
        await Future.delayed(const Duration(milliseconds: 50));

        // Recent 5★ timeline automatically updated to 3 (Flins, Keqing, Ineffa) - no Mona
        final updatedRecent = container.read(recentFiveStarsProvider);
        expect(updatedRecent.length, 3);
        expect(updatedRecent.any((w) => w.itemName == 'Mona'), isFalse);
        expect(container.read(overviewProvider).recentFiveStars.length, 3);

        // Statistics automatically recomputed
        final updatedStats = container.read(statisticsProvider);
        expect(updatedStats.totalFiveStars, 3);
        expect(updatedStats.totalWishes, initialStats.totalWishes - 1);
      });

      test('Account Switching: changing account updates Title, Overview, Planner, and Statistics', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        await container.read(resourcesProvider.future);
        await container.read(allWishesForAccountProvider.future);

        // Active account starts as America
        expect(
          container.read(activeAccountProvider)?.nickname,
          'Traveler Lumine',
        );
        expect(container.read(characterPityProvider).currentPity, 63);
        expect(container.read(resourceSummaryProvider).executableWishes, 94);
        expect(container.read(recentFiveStarsProvider).length, 4);

        // Switch to Europe account
        await container
            .read(activeAccountProvider.notifier)
            .selectAccount('acc_europe_alt');
        await Future.delayed(const Duration(milliseconds: 50));

        // Verify active account switched
        expect(container.read(activeAccountProvider)?.nickname, 'Aether Alt');

        // Europe character pity is 18 (Raiden Shogun won at 55, then 18 pulls)
        expect(container.read(characterPityProvider).currentPity, 18);
        expect(container.read(overviewProvider).characterPity.currentPity, 18);

        // Europe resources: 3200 primos (20) + 5 fates = 25 executable wishes
        expect(container.read(resourceSummaryProvider).executableWishes, 25);
        expect(container.read(overviewProvider).resources.executableWishes, 25);

        // Europe recent 5★ only has Raiden Shogun
        final euRecent = container.read(recentFiveStarsProvider);
        expect(euRecent.length, 1);
        expect(euRecent.first.itemName, 'Raiden Shogun');
      });

      testWidgets(
        'UI Widget Integration: Desktop shell displays exactly 94 wishes and 63 pity',
        (WidgetTester tester) async {
          tester.view.physicalSize = const Size(1920, 1080);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                repositoryOverridesProvider.overrideWithValue(
                  createFixtureRepositoryBundle(),
                ),
              ],
              child: const WishTrackerApp(),
            ),
          );

          await tester.pumpAndSettle();

          // Verify 94 total wishes is displayed in Available Savings card
          expect(find.text('94'), findsWidgets);
          expect(find.text('wishes ready'), findsOneWidget);

          // Verify 95 total wishes is NOT displayed
          expect(find.text('95'), findsNothing);

          // Verify Hero pity shows 63
          expect(find.text('63'), findsOneWidget);
          expect(find.text('/ 90'), findsOneWidget);
          expect(find.text('27 pulls to hard pity'), findsOneWidget);
          expect(find.text('11 pulls to soft pity (74)'), findsOneWidget);

          // Verify Next Target Card displays Columbina
          expect(find.text('Columbina C0'), findsOneWidget);
          expect(find.text('Target: September 25, 2026'), findsOneWidget);

          // Verify navigating to Statistics displays data-driven peak zone (50.0%, NOT hardcoded 31.4%)
          await tester.tap(find.text('Statistics'));
          await tester.pumpAndSettle();
          expect(find.text('Peak zone: 76–80 pulls (50.0%)'), findsOneWidget);
          expect(find.text('Peak zone: 76–80 pulls (31.4%)'), findsNothing);
        },
      );

      testWidgets(
        'PityDistributionChart: Peak zone label is 100% data-driven and handles empty/custom buckets',
        (WidgetTester tester) async {
          // 1. Empty buckets
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: PityDistributionChart(buckets: [])),
            ),
          );
          expect(find.text('No 5★ pulls recorded'), findsOneWidget);

          // 2. Custom single peak at early pity (1-20)
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: const PityDistributionChart(
                  buckets: [
                    PityDistributionBucket(
                      label: '1–20',
                      count: 5,
                      percentage: 100.0,
                    ),
                    PityDistributionBucket(
                      label: '21–40',
                      count: 0,
                      percentage: 0.0,
                    ),
                  ],
                ),
              ),
            ),
          );
          expect(find.text('Peak zone: 1–20 pulls (100.0%)'), findsOneWidget);
        },
      );
    },
  );
}
