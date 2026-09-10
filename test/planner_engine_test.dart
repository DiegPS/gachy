import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/planner_target.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/planner_engine.dart';

void main() {
  group('PlannerEngine Tests', () {
    const engine = PlannerEngine();

    test('Single copy at 0 pity, not guaranteed requires 180 worst case', () {
      final pulls = engine.calculatePullsForSingleCopy(
        isWeapon: false,
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      );

      expect(pulls.worstCase, 180);
      expect(pulls.expected, 90);
      expect(pulls.expected <= pulls.worstCase, isTrue);
    });

    test('Single copy at 89 pity, guaranteed requires 1 pull worst case and expected <= worstCase', () {
      final pulls = engine.calculatePullsForSingleCopy(
        isWeapon: false,
        currentPity: 89,
        guaranteeState: GuaranteeState.guaranteed,
      );

      expect(pulls.worstCase, 1);
      // Ensure expected is never greater than worstCase (fixing prior mathematical inversion bug)
      expect(pulls.expected, 1);
      expect(pulls.expected <= pulls.worstCase, isTrue);
    });

    test('Single copy at 63 pity, not guaranteed requires 27 + 90 = 117 worst case', () {
      final pulls = engine.calculatePullsForSingleCopy(
        isWeapon: false,
        currentPity: 63,
        guaranteeState: GuaranteeState.notGuaranteed,
      );

      expect(pulls.worstCase, 117);
      expect(pulls.expected <= pulls.worstCase, isTrue);
    });

    test('Weapon banner at 42 pity requires 38 pulls to hard pity (80)', () {
      final pulls = engine.calculatePullsForSingleCopy(
        isWeapon: true,
        currentPity: 42,
        guaranteeState: GuaranteeState.guaranteed,
      );

      expect(pulls.worstCase, 38);
      expect(pulls.expected <= pulls.worstCase, isTrue);
    });

    test('Multi-copy calculations: C0 to C6 and R1 to R5', () {
      PlannerTarget createTarget(
        String name,
        WishItemType type,
        String desiredState,
      ) {
        return PlannerTarget(
          id: 't_$name',
          accountId: 'acc1',
          name: name,
          itemType: type,
          desiredState: desiredState,
          priority: TargetPriority.hardLock,
          estimatedDate: DateTime(2026, 6, 1),
          requiredWorstCasePulls: 0,
          requiredExpectedPulls: 0,
        );
      }

      // C0 is 1 copy
      final c0Target = createTarget('Columbina', WishItemType.character, 'C0');
      final c0Pulls = engine.calculatePullsForTarget(
        target: c0Target,
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      );
      expect(c0Pulls.worstCase, 180);

      // C1 is 2 copies: 1st copy worst case 180, 2nd copy worst case 180 = 360
      final c1Target = createTarget('Columbina', WishItemType.character, 'C1');
      final c1Pulls = engine.calculatePullsForTarget(
        target: c1Target,
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      );
      expect(c1Pulls.worstCase, 360);

      // C6 is 7 copies
      final c6Target = createTarget('Columbina', WishItemType.character, 'C6');
      final c6Pulls = engine.calculatePullsForTarget(
        target: c6Target,
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      );
      expect(c6Pulls.worstCase, 180 * 7);

      // R1 is 1 copy (worst case on weapon banner with Fate Point = 160)
      final r1Target = createTarget('Signature', WishItemType.weapon, 'R1');
      final r1Pulls = engine.calculatePullsForTarget(
        target: r1Target,
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      );
      expect(r1Pulls.worstCase, 160);

      // R5 is 5 copies: 160 * 5 = 800
      final r5Target = createTarget('Signature', WishItemType.weapon, 'R5');
      final r5Pulls = engine.calculatePullsForTarget(
        target: r5Target,
        currentPity: 0,
        guaranteeState: GuaranteeState.notGuaranteed,
      );
      expect(r5Pulls.worstCase, 800);
    });

    test(
      'Simulation flags insufficient resources when target exceeds available',
      () {
        final target = PlannerTarget(
          id: 't1',
          accountId: 'acc1',
          name: 'Columbina',
          itemType: WishItemType.character,
          desiredState: 'C0',
          priority: TargetPriority.hardLock,
          estimatedDate: DateTime.now().add(const Duration(days: 10)),
          requiredWorstCasePulls: 180,
          requiredExpectedPulls: 95,
        );

        const resources = ResourceState(
          primogems: 1600, // 10 wishes
          intertwinedFates: 5, // 15 total wishes
        );

        const charPity = BannerPityInfo(
          bannerType: BannerType.characterEvent,
          currentPity: 0,
          fourStarPity: 0,
          guaranteeState: GuaranteeState.notGuaranteed,
        );

        const weaponPity = BannerPityInfo(
          bannerType: BannerType.weaponEvent,
          currentPity: 0,
          fourStarPity: 0,
          guaranteeState: GuaranteeState.unknown,
        );

        final result = engine.evaluatePlan(
          targets: [target],
          currentResources: resources,
          characterPity: charPity,
          weaponPity: weaponPity,
          incomeSources: [],
        );

        expect(result.areAllTargetsSafe, isFalse);
        expect(
          result.targetResults.first.feasibility,
          TargetFeasibility.insufficient,
        );
      },
    );

    test(
      'Sequential targets accumulate pulls correctly and distinguish priority',
      () {
        final target1 = PlannerTarget(
          id: 't1',
          accountId: 'acc1',
          name: 'Columbina',
          itemType: WishItemType.character,
          desiredState: 'C0',
          priority: TargetPriority.hardLock,
          estimatedDate: DateTime.now().add(const Duration(days: 10)),
          requiredWorstCasePulls: 100,
          requiredExpectedPulls: 60,
        );

        final target2 = PlannerTarget(
          id: 't2',
          accountId: 'acc1',
          name: 'Signature Weapon',
          itemType: WishItemType.weapon,
          desiredState: 'R1',
          priority: TargetPriority.oneShot,
          estimatedDate: DateTime.now().add(const Duration(days: 20)),
          requiredWorstCasePulls: 80,
          requiredExpectedPulls: 65,
        );

        const resources = ResourceState(
          primogems: 16000, // 100 wishes
          intertwinedFates: 0,
        );

        const charPity = BannerPityInfo(
          bannerType: BannerType.characterEvent,
          currentPity: 0,
          fourStarPity: 0,
          guaranteeState: GuaranteeState.guaranteed,
        );

        const weaponPity = BannerPityInfo(
          bannerType: BannerType.weaponEvent,
          currentPity: 0,
          fourStarPity: 0,
          guaranteeState: GuaranteeState.guaranteed,
        );

        final result = engine.evaluatePlan(
          targets: [target1, target2],
          currentResources: resources,
          characterPity: charPity,
          weaponPity: weaponPity,
          incomeSources: [],
        );

        // Target 1 has 100 available pulls for worst-case of 100 -> safe
        expect(result.targetResults[0].feasibility, TargetFeasibility.safe);
        // Target 2 comes after target 1 which consumed 100 pulls, so 0 pulls remain -> insufficient
        expect(
          result.targetResults[1].feasibility,
          TargetFeasibility.insufficient,
        );
      },
    );
  });
}
