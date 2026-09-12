import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gachy/core/time/clock_provider.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/database/database_provider.dart';
import 'package:gachy/data/reference/banner_entry.dart';
import 'package:gachy/data/repositories/drift/drift_weapon_fate_repository.dart';
import 'package:gachy/domain/models/planner_target.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/features/planner/providers/planner_provider.dart';
import 'package:gachy/features/wishes/providers/current_banner_provider.dart';
import 'package:gachy/features/wishes/providers/weapon_fate_provider.dart';

import '../../support/fixture_repository_bundle.dart';

void main() {
  final start = DateTime.utc(2026, 9, 10);

  testWidgets(
    'planner clock refreshes at the deadline while the app stays open',
    (tester) async {
      var now = start;
      final target = PlannerTarget(
        id: 'clock',
        accountId: 'a',
        name: 'Clock',
        itemType: WishItemType.character,
        priority: TargetPriority.hardLock,
        availableFrom: start,
        deadline: start.add(const Duration(seconds: 2)),
      );
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          plannerTargetsProvider.overrideWith((ref) => Stream.value([target])),
        ],
      );
      final subscription = container.listen(
        plannerNowProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await container.read(plannerTargetsProvider.future);
      await tester.pump();
      expect(container.read(plannerNowProvider), start);
      now = start.add(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(plannerNowProvider), now);
      expect(
        target.deadline.isBefore(container.read(plannerNowProvider)),
        isTrue,
      );
      subscription.close();
      container.dispose();
    },
  );

  test(
    'weapon path persists its selection and rejects stale account/banner saves',
    () async {
      final db = AppDatabase.forTesting();
      final fixtures = createFixtureRepositoryBundle();
      final account = fixtures.initialActiveAccount!;
      await db.accountDao.insertAccount(
        AccountsTableCompanion.insert(
          id: account.internalId,
          uid: account.uid,
          createdAt: start,
          lastUsedAt: start,
        ),
      );
      final repo = DriftWeaponFateRepository(db);
      BannerEntry banner(String id) => BannerEntry.universal(
        id: id,
        version: 'test',
        phase: 1,
        gachaType: '302',
        featuredItemId: '11501',
        featuredName: 'First',
        secondaryFeaturedItemId: '12501',
        secondaryFeaturedName: 'Second',
        universalStartUtc: start,
        universalEndUtc: start.add(const Duration(days: 10)),
      );
      var current = banner('first_banner');
      final container = ProviderContainer(
        overrides: [
          repositoryOverridesProvider.overrideWithValue(fixtures),
          weaponFateRepositoryProvider.overrideWithValue(repo),
          currentWeaponBannerProvider.overrideWith((ref) async => current),
          clockProvider.overrideWithValue(() => start),
        ],
      );
      expect(await container.read(activeWeaponFateProvider.future), isNull);
      await container
          .read(activeWeaponFateProvider.notifier)
          .save(
            accountId: account.internalId,
            bannerId: current.id,
            points: 1,
            selectedWeaponItemId: '12501',
          );
      final loaded = await container.read(activeWeaponFateProvider.future);
      expect(loaded?.selectedWeaponItemId, '12501');
      expect(loaded?.fatePoints, 1);
      expect(
        (await repo.getState(
          accountId: account.internalId,
          bannerId: current.id,
        ))?.selectedWeaponItemId,
        '12501',
      );
      await expectLater(
        container
            .read(activeWeaponFateProvider.notifier)
            .save(
              accountId: 'different_account',
              bannerId: current.id,
              points: 1,
              selectedWeaponItemId: '12501',
            ),
        throwsStateError,
      );
      await expectLater(
        container
            .read(activeWeaponFateProvider.notifier)
            .save(
              accountId: account.internalId,
              bannerId: current.id,
              points: 1,
              selectedWeaponItemId: 'not_featured',
            ),
        throwsArgumentError,
      );
      current = banner('second_banner');
      container.invalidate(currentWeaponBannerProvider);
      expect(await container.read(activeWeaponFateProvider.future), isNull);
      await expectLater(
        container
            .read(activeWeaponFateProvider.notifier)
            .save(
              accountId: account.internalId,
              bannerId: 'first_banner',
              points: 1,
              selectedWeaponItemId: '12501',
            ),
        throwsStateError,
      );
      container.dispose();
      await db.close();
    },
  );
}
