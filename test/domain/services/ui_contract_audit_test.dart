import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/income_source.dart';
import 'package:gachy/domain/models/pity_status.dart';
import 'package:gachy/domain/models/planner_target.dart';
import 'package:gachy/domain/models/resource_state.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/services/planner_engine.dart';
import 'package:gachy/domain/models/weapon_fate_state.dart';
import 'package:gachy/domain/services/planner_configuration.dart';

void main() {
  final now = DateTime.utc(2026, 9, 10);
  const engine = PlannerEngine();
  const characterPity = BannerPityInfo(
    bannerType: BannerType.characterEvent,
    currentPity: 0,
    fourStarPity: 0,
    guaranteeState: GuaranteeState.notGuaranteed,
  );
  const weaponPity = BannerPityInfo(
    bannerType: BannerType.weaponEvent,
    currentPity: 42,
    fourStarPity: 0,
    guaranteeState: GuaranteeState.notGuaranteed,
    fatePoints: 0,
  );

  PlannerTarget target({bool weapon = false, DateTime? deadline}) =>
      PlannerTarget(
        id: 'audit',
        accountId: 'audit',
        name: 'Audit target',
        canonicalItemId: weapon ? 'audit_weapon' : null,
        bannerInstanceId: weapon ? 'audit_banner' : null,
        itemType: weapon ? WishItemType.weapon : WishItemType.character,
        priority: TargetPriority.hardLock,
        availableFrom: now.subtract(const Duration(days: 20)),
        deadline: deadline ?? now.add(const Duration(days: 21)),
      );

  test('expired target is invalid even with sufficient reserves', () {
    final result = engine.evaluatePlan(
      targets: [target(deadline: now.subtract(const Duration(days: 1)))],
      currentResources: const ResourceState(intertwinedFates: 180),
      characterPity: characterPity,
      weaponPity: weaponPity,
      incomeSources: [],
      now: now,
    );
    expect(result.isChronologyValid, isFalse);
    expect(result.areAllTargetsSafe, isFalse);
  });

  test(
    'first weapon target applies only the matching configured fate point',
    () {
      PlannerSimulationResult run(int points) => engine.evaluatePlan(
        targets: [target(weapon: true)],
        currentResources: const ResourceState(),
        characterPity: characterPity,
        weaponPity: weaponPity.copyWith(fatePoints: points),
        weaponFateState: WeaponFateState(
          accountId: 'audit',
          bannerId: 'audit_banner',
          fatePoints: points,
          selectedWeaponItemId: 'audit_weapon',
          updatedAt: now,
        ),
        incomeSources: [],
        now: now,
      );
      expect(run(0).totalWorstCaseWishesNeeded, 118);
      expect(run(1).totalWorstCaseWishesNeeded, 38);
    },
  );

  test('aggregate ends at the final target deadline', () {
    final result = engine.evaluatePlan(
      targets: [target(deadline: now.add(const Duration(days: 1)))],
      currentResources: const ResourceState(),
      characterPity: characterPity,
      weaponPity: weaponPity,
      incomeSources: [
        IncomeSource(
          id: 'income',
          name: 'Audit daily income',
          amount: 160,
          frequency: IncomeFrequency.daily,
          startDate: now,
          endDate: now.add(const Duration(days: 100)),
          isEnabled: true,
        ),
      ],
      now: now,
    );
    expect(result.targetResults.single.projectedAvailableWishes, 1);
    expect(result.totalAvailableWishes, 1);
  });

  test('single attempts validate exactly one additional copy', () {
    final base = target().copyWith(priority: TargetPriority.oneShot);
    const configuration = PlannerConfiguration();
    expect(
      configuration.validateTarget(base.copyWith(desiredCopies: 1), now),
      isNull,
    );
    expect(
      configuration.validateTarget(base.copyWith(desiredCopies: 7), now),
      PlannerValidationIssue.copies,
    );
    expect(
      configuration.validateTarget(
        base.copyWith(currentCopies: 5, desiredCopies: 6),
        now,
      ),
      isNull,
    );
  });

  test(
    'deadline summaries preserve reserves when converting projected income',
    () {
      final result = engine.evaluatePlan(
        targets: [target(deadline: now.add(const Duration(days: 1)))],
        currentResources: const ResourceState(primogems: 100),
        characterPity: characterPity,
        weaponPity: weaponPity,
        incomeSources: [
          IncomeSource(
            id: 'daily',
            name: 'Daily',
            amount: 60,
            frequency: IncomeFrequency.daily,
            startDate: now,
            endDate: now.add(const Duration(days: 2)),
            isEnabled: true,
          ),
        ],
        now: now,
      );
      expect(result.totalCurrentWishes, 0);
      expect(result.targetResults.single.projectedAvailableWishes, 1);
      expect(result.targetResults.single.projectedIncomeWishes, 1);
      expect(result.totalProjectedIncomeWishes, 1);
      expect(result.totalAvailableWishes, 1);
    },
  );

  test('other banner, other weapon and missing identity cannot grant fate guarantee', () {
    for (final identity in [
      ('other_banner', 'audit_weapon'),
      ('audit_banner', 'other_weapon'),
      ('audit_banner', null),
    ]) {
      final result = engine.evaluatePlan(
        targets: [target(weapon: true)],
        currentResources: const ResourceState(),
        characterPity: characterPity,
        weaponPity: weaponPity,
        weaponFateState: WeaponFateState(
          accountId: 'audit',
          bannerId: identity.$1,
          fatePoints: 1,
          selectedWeaponItemId: identity.$2,
          updatedAt: now,
        ),
        incomeSources: [],
        now: now,
      );
      expect(result.totalWorstCaseWishesNeeded, 118);
    }
  });

  test('late income cannot make an earlier unaffordable target viable', () {
    final result = engine.evaluatePlan(
      targets: [
        target(deadline: now.add(const Duration(days: 1))),
        target(deadline: now.add(const Duration(days: 90)))
            .copyWith(id: 'later', orderIndex: 1),
      ],
      currentResources: const ResourceState(),
      characterPity: characterPity,
      weaponPity: weaponPity,
      incomeSources: [
        IncomeSource(
          id: 'later_income',
          name: 'Later',
          amount: 100000,
          frequency: IncomeFrequency.oneTime,
          startDate: now.add(const Duration(days: 30)),
          endDate: now.add(const Duration(days: 90)),
          isEnabled: true,
        ),
      ],
      now: now,
    );
    expect(
      result.totalAvailableWishes,
      greaterThan(result.totalExpectedWishesNeeded),
    );
    expect(result.isExpectedBudgetCovered, isFalse);
    expect(result.areAllTargetsSafe, isFalse);
  });
}
