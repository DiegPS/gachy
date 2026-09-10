import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/income_source.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/planner_state_machine.dart';
import 'package:wish_tracker/domain/models/planner_target.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/planner_engine.dart';

void main() {
  group('Phase 4 — Rigorous Planner Engine Tests', () {
    const engine = PlannerEngine();
    final fixedNow = DateTime(2026, 9, 6, 12, 0);

    // =========================================================================
    // 1. CANONICAL TARGET OWNERSHIP AND COPIES NEEDED
    // =========================================================================
    group('1. Canonical Copies Needed Calculation', () {
      PlannerTarget makeChar(int currentCopies, int desiredCopies) {
        return PlannerTarget(
          id: 'test_c',
          accountId: 'acc1',
          name: 'Vesna',
          itemType: WishItemType.character,
          currentCopies: currentCopies,
          desiredCopies: desiredCopies,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 21)),
        );
      }

      PlannerTarget makeWeapon(int currentCopies, int desiredCopies) {
        return PlannerTarget(
          id: 'test_w',
          accountId: 'acc1',
          name: 'Vesna Weapon',
          itemType: WishItemType.weapon,
          currentCopies: currentCopies,
          desiredCopies: desiredCopies,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 21)),
        );
      }

      test('Unowned to C0 requires exactly 1 copy (not 0)', () {
        final t = makeChar(0, 1);
        expect(t.currentState, 'Unowned');
        expect(t.desiredState, 'C0');
        expect(t.copiesNeeded, 1);
      });

      test('C0 to C1 requires exactly 1 copy', () {
        final t = makeChar(1, 2);
        expect(t.currentState, 'C0');
        expect(t.desiredState, 'C1');
        expect(t.copiesNeeded, 1);
      });

      test('C1 to C2 requires exactly 1 copy', () {
        final t = makeChar(2, 3);
        expect(t.currentState, 'C1');
        expect(t.desiredState, 'C2');
        expect(t.copiesNeeded, 1);
      });

      test('C0 to C6 requires exactly 6 copies', () {
        final t = makeChar(1, 7);
        expect(t.currentState, 'C0');
        expect(t.desiredState, 'C6');
        expect(t.copiesNeeded, 6);
      });

      test('Unowned to R1 requires exactly 1 copy (not 0)', () {
        final t = makeWeapon(0, 1);
        expect(t.currentState, 'Unowned');
        expect(t.desiredState, 'R1');
        expect(t.copiesNeeded, 1);
      });

      test('R1 to R3 requires exactly 2 copies', () {
        final t = makeWeapon(1, 3);
        expect(t.currentState, 'R1');
        expect(t.desiredState, 'R3');
        expect(t.copiesNeeded, 2);
      });

      test('R4 to R5 requires exactly 1 copy', () {
        final t = makeWeapon(4, 5);
        expect(t.currentState, 'R4');
        expect(t.desiredState, 'R5');
        expect(t.copiesNeeded, 1);
      });

      test('Target already at or above desired copies requires 0 pulls', () {
        final t = makeChar(3, 2); // already C2, desired C1
        expect(t.copiesNeeded, 0);
        final pulls = engine.calculatePullsForTarget(
          target: t,
          characterState: const CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponState: const WeaponPlannerState(currentPity: 0),
        );
        expect(pulls.worstCase, 0);
        expect(pulls.expected, 0);
      });
    });

    // =========================================================================
    // 2. ONE SHOT MULTI-BRANCHING & QUEUE PROTECTION WORST-CASE
    // =========================================================================
    group('2. ONE SHOT Multi-Branching & Queue Protection', () {
      test('ONE SHOT character produces both Win and Loss weighted branches in state tree', () {
        final oneShotTarget = PlannerTarget(
          id: 't_one_shot',
          accountId: 'acc1',
          name: 'Vesna',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.oneShot,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );

        final sim = engine.evaluatePlan(
          targets: [oneShotTarget],
          currentResources: const ResourceState(primogems: 14400), // 90 wishes
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: const [],
          now: fixedNow,
        );

        expect(sim.targetResults.length, 1);
        final result = sim.targetResults.first;
        final branches = result.stateDistributionAfter.branches;

        expect(branches.length, 2);
        final winBranch = branches.firstWhere(
          (b) => b.branchName == 'promo_won',
        );
        final lossBranch = branches.firstWhere(
          (b) => b.branchName == 'lost_50_50_guaranteed_next',
        );

        expect(winBranch.targetAcquired, isTrue);
        expect(
          winBranch.characterState.guaranteeState,
          GuaranteeState.notGuaranteed,
        );

        expect(lossBranch.targetAcquired, isFalse);
        expect(
          lossBranch.characterState.guaranteeState,
          GuaranteeState.guaranteed,
        );
      });

      test('Winning ONE SHOT is worse for future HARD LOCK: engine detects adverse branch', () {
        // Target 1: ONE SHOT Vesna at 0 pity, 50/50 -> worst case 90
        // Target 2: HARD LOCK Colombina at 0 pity
        // If Target 1 wins: Target 2 starts 50/50 -> worst case 180. Total queue worst case = 270.
        // If Target 1 loses: Target 2 starts guaranteed -> worst case 90. Total queue worst case = 180.
        // To protect Target 2 under worst case, the required queue budget is 270!
        final target1 = PlannerTarget(
          id: 't1',
          accountId: 'acc1',
          name: 'Vesna',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.oneShot,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );

        final target2 = PlannerTarget(
          id: 't2',
          accountId: 'acc1',
          name: 'Colombina',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow.add(const Duration(days: 21)),
          deadline: fixedNow.add(const Duration(days: 42)),
          orderIndex: 1,
        );

        // Case A: User has 200 wishes (enough for 90 + 90, but NOT enough for 90 + 180 = 270)
        final simInsufficientForWinBranch = engine.evaluatePlan(
          targets: [target1, target2],
          currentResources: const ResourceState(primogems: 32000), // 200 wishes
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: const [],
          now: fixedNow,
        );

        // Target 1 must be flagged as risking Target 2's protection!
        final t1Result = simInsufficientForWinBranch.targetResults[0];
        expect(t1Result.feasibility, TargetFeasibility.risk);
        expect(t1Result.verdictTitle, contains('Pone en riesgo la reserva'));
        expect(t1Result.verdictDescription, contains('Colombina'));
        expect(t1Result.shortfall, 70); // 270 - 200 = 70 shortfall

        // Case B: User has 270 wishes (fully covers the adverse 90 + 180 branch)
        final simFullyProtected = engine.evaluatePlan(
          targets: [target1, target2],
          currentResources: const ResourceState(primogems: 43200), // 270 wishes
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: const [],
          now: fixedNow,
        );

        expect(
          simFullyProtected.targetResults[0].feasibility,
          TargetFeasibility.safe,
        );
        expect(
          simFullyProtected.targetResults[1].feasibility,
          TargetFeasibility.safe,
        );
      });
    });

    // =========================================================================
    // 3. WEAPON BANNER 5.0+ RULES AND BANNER SCOPING
    // =========================================================================
    group('3. Weapon Banner 5.0+ Rules & Banner Scope', () {
      test('Current banner with Fate Point = 1 requires 80 - currentPity', () {
        final weaponTarget = PlannerTarget(
          id: 'w1',
          accountId: 'acc1',
          name: 'Signature',
          canonicalItemId: '11501',
          bannerInstanceId: '302_active',
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );

        final pulls = engine.calculatePullsForTarget(
          target: weaponTarget,
          characterState: const CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponState: const WeaponPlannerState(
            currentPity: 35,
            fatePoints: 1, // Fate point configured for current banner
            isCurrentBannerScope: true,
            epitomizedTargetItemId: '11501',
            currentWeaponBannerInstanceId: '302_active',
          ),
        );

        // Under 5.0+ rules with 1 fate point: guaranteed next 5★ = 80 - 35 = 45 pulls
        expect(pulls.worstCase, 45);
        expect(pulls.expected <= pulls.worstCase, isTrue);
      });

      test(
        'Current banner with Fate Point = 0 requires (80 - P) + 80 = 160 - P',
        () {
          final weaponTarget = PlannerTarget(
            id: 'w1',
            accountId: 'acc1',
            name: 'Signature',
            itemType: WishItemType.weapon,
            currentCopies: 0,
            desiredCopies: 1,
            priority: TargetPriority.hardLock,
            availableFrom: fixedNow,
            deadline: fixedNow.add(const Duration(days: 20)),
          );

          final pulls = engine.calculatePullsForTarget(
            target: weaponTarget,
            characterState: const CharacterPlannerState(
              currentPity: 0,
              guaranteeState: GuaranteeState.notGuaranteed,
            ),
            weaponState: const WeaponPlannerState(
              currentPity: 20,
              fatePoints: 0,
              isCurrentBannerScope: true,
            ),
          );

          // Worst case: 2 cycles = (80 - 20) + 80 = 140 pulls
          expect(pulls.worstCase, 140);
          expect(pulls.expected <= pulls.worstCase, isTrue);
        },
      );

      test(
        'Future banner weapon target resets Fate Points to 0 but carries pity',
        () {
          final futureWeaponTarget = PlannerTarget(
            id: 'w_future',
            accountId: 'acc1',
            name: 'Future Greatsword',
            itemType: WishItemType.weapon,
            currentCopies: 0,
            desiredCopies: 1,
            priority: TargetPriority.hardLock,
            availableFrom: fixedNow.add(const Duration(days: 45)),
            deadline: fixedNow.add(const Duration(days: 65)),
          );

          final pulls = engine.calculatePullsForTarget(
            target: futureWeaponTarget,
            characterState: const CharacterPlannerState(
              currentPity: 0,
              guaranteeState: GuaranteeState.notGuaranteed,
            ),
            weaponState: const WeaponPlannerState(
              currentPity: 30,
              fatePoints: 1, // Manually configured on old banner
              isCurrentBannerScope: false, // Future banner resets Fate Points!
            ),
          );

          // Fate points reset to 0, pity 30 carries: (80 - 30) + 80 = 130 pulls
          expect(pulls.worstCase, 130);
        },
      );
    });

    // =========================================================================
    // 4. OPTIONAL TARGET RESERVATION & HARD LOCK PROTECTION
    // =========================================================================
    group('4. Optional Target Preservation of Hard Lock Reserves', () {
      test('OPTIONAL target is marked as risk if spending compromises later HARD LOCK', () {
        final optTarget = PlannerTarget(
          id: 't_opt',
          accountId: 'acc1',
          name: 'Ineffa',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.optional,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
          orderIndex: 0,
        );

        final hardLockTarget = PlannerTarget(
          id: 't_lock',
          accountId: 'acc1',
          name: 'Flins',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow.add(const Duration(days: 21)),
          deadline: fixedNow.add(const Duration(days: 42)),
          orderIndex: 1,
        );

        // Total available: 220 wishes
        // Ineffa (worst case 180) + Flins (worst case 180) = 360 needed
        // If user pulls Ineffa, only 40 wishes remain for Flins (who needs 180)!
        final sim = engine.evaluatePlan(
          targets: [optTarget, hardLockTarget],
          currentResources: const ResourceState(primogems: 35200), // 220 wishes
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: const [],
          now: fixedNow,
        );

        expect(sim.targetResults[0].feasibility, TargetFeasibility.risk);
        expect(sim.targetResults[0].verdictTitle, 'Pone en riesgo la reserva');
        expect(sim.targetResults[0].verdictDescription, contains('Flins'));
      });
    });

    // =========================================================================
    // 5. CHRONOLOGY CAUSALITY VALIDATION
    // =========================================================================
    group('5. Chronology Causality Validation', () {
      test('Flags invalidChronology when a subsequent target in queue expires before previous target starts', () {
        final targetA = PlannerTarget(
          id: 'tA',
          accountId: 'acc1',
          name: 'October Character',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: DateTime(2026, 10, 1),
          deadline: DateTime(2026, 10, 21),
          orderIndex: 0,
        );

        final targetB = PlannerTarget(
          id: 'tB',
          accountId: 'acc1',
          name: 'September Character',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: DateTime(2026, 9, 1),
          deadline: DateTime(
            2026,
            9,
            21,
          ), // Expires before Target A even begins!
          orderIndex: 1,
        );

        final sim = engine.evaluatePlan(
          targets: [targetA, targetB],
          currentResources: const ResourceState(primogems: 50000),
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: const [],
          now: fixedNow,
        );

        expect(sim.isChronologyValid, isFalse);
        expect(
          sim.chronologyErrorMessage,
          contains('expires before preceding target'),
        );
        expect(sim.overallPlanVerdict, contains('Error de cronología'));
      });
    });

    // =========================================================================
    // 6. STRICTLY FORWARD-LOOKING OPT-IN INCOME
    // =========================================================================
    group('6. Strictly Forward-Looking Opt-In Income', () {
      test('Disabled income source yields 0 primogems', () {
        final disabledSource = IncomeSource(
          id: 'inc1',
          name: 'Daily Commissions',
          amount: 60,
          frequency: IncomeFrequency.daily,
          startDate: fixedNow.subtract(const Duration(days: 30)),
          endDate: fixedNow.add(const Duration(days: 30)),
          isEnabled: false,
        );

        expect(
          disabledSource.calculateProjectedPrimogems(
            fixedNow.add(const Duration(days: 10)),
            now: fixedNow,
          ),
          0,
        );
      });

      test('Income source with past startDate only calculates days from injected now', () {
        final dailySource = IncomeSource(
          id: 'inc1',
          name: 'Daily Commissions',
          amount: 60,
          frequency: IncomeFrequency.daily,
          startDate: fixedNow.subtract(
            const Duration(days: 100),
          ), // 100 days ago
          endDate: fixedNow.add(const Duration(days: 20)),
          isEnabled: true,
        );

        // From fixedNow to fixedNow + 10 days = exactly 10 days (600 primos), NOT 110 days!
        final projected = dailySource.calculateProjectedPrimogems(
          fixedNow.add(const Duration(days: 10)),
          now: fixedNow,
        );
        expect(projected, 600);
      });
    });

    // =========================================================================
    // 7. PROBABILITY ASSUMPTION PROFILE VALIDATION
    // =========================================================================
    group('7. Probability Model Quantiles and Invariants', () {
      test('Expected < Safe (P80) < Bad Luck (P95) <= Worst Case', () {
        final target = PlannerTarget(
          id: 't_model',
          accountId: 'acc1',
          name: 'Vesna',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 21)),
        );

        final pulls = engine.calculatePullsForTarget(
          target: target,
          characterState: const CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponState: const WeaponPlannerState(currentPity: 0),
        );

        expect(pulls.worstCase, 180);
        expect(
          pulls.expected < pulls.safe,
          isTrue,
          reason:
              'Expected (${pulls.expected}) must be less than Safe (${pulls.safe})',
        );
        expect(
          pulls.safe < pulls.badLuck,
          isTrue,
          reason:
              'Safe (${pulls.safe}) must be less than Bad Luck (${pulls.badLuck})',
        );
        expect(
          pulls.badLuck <= pulls.worstCase,
          isTrue,
          reason:
              'Bad Luck (${pulls.badLuck}) must not exceed Worst Case (${pulls.worstCase})',
        );

        // Verify probabilities
        expect(pulls.safeProbability >= 0.80, isTrue);
        expect(pulls.badLuckProbability >= 0.95, isTrue);
        expect(pulls.worstCaseProbability, 1.0);
      });
    });
  });
}
