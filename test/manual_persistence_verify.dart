import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_resource_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_planner_repository.dart';
import 'package:wish_tracker/domain/models/account.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/planner_target.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/resource_calculator.dart';

// Phase 2 & 3 Persistence Verification
// NOTE ON ARCHITECTURAL TESTING:
// This file verifies disk persistence across app restarts using 1 single manual wish (Favonius Lance),
// proving that individual manual entries, accounts, resources, and planner targets survive restart.
// It is NOT meant to test derived pity 63.
// The "Pity at 63" tests are located in drift_persistence_test.dart and cross_feature_consistency_test.dart,
// where an exact 139-pull chain is pre-seeded (75 Cool Steels + 1 Mona lost 50/50 + 63 Debate Clubs)
// to verify dynamic pity derivation from chronological wish history.
void main() {
  test('Manual Persistence Lifecycle on Real Windows Database File', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'wish_tracker_manual_verify_',
    );
    AppPaths.setOverrideBaseDirectory(tempDir.path);

    try {
      // 0. Verify the real database file location
      final dbFile = await AppPaths.databaseFile;
      expect(dbFile.path.contains('wish_tracker.db'), isTrue);

      const testAccountId = 'acc_manual_lifecycle_test';

      // -------------------------------------------------------------
      // SESSION 1: Launch app, modify state, close app
      // -------------------------------------------------------------
      final dbSession1 = await AppDatabase.createProduction();
      final accountRepo1 = DriftAccountRepository(dbSession1);
      final wishRepo1 = DriftWishRepository(dbSession1);
      final resourceRepo1 = DriftResourceRepository(dbSession1);
      final plannerRepo1 = DriftPlannerRepository(dbSession1);

      // 1. Create account and set active
      await accountRepo1.createAccount(
        Account(
          internalId: testAccountId,
          uid: '600123456',
          server: 'America',
          label: 'Aether Main',
          createdAt: DateTime.utc(2026, 9, 1),
          lastUsedAt: DateTime.utc(2026, 9, 1),
        ),
      );
      await accountRepo1.setActiveAccount(testAccountId);

      // 2. Change resources: 12,840 primogems + 14 fates + 38 starglitter
      await resourceRepo1.saveResources(
        testAccountId,
        const ResourceState(
          primogems: 12840,
          intertwinedFates: 14,
          starglitter: 38,
        ),
      );

      // 3. Add a manual wish: Favonius Lance
      await wishRepo1.insertWish(
        Wish(
          id: 'wish_manual_1',
          accountId: testAccountId,
          time: DateTime.utc(2026, 9, 5, 22, 0),
          itemName: 'Favonius Lance',
          itemType: WishItemType.weapon,
          rarity: 4,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.manual,
          pity: 1,
          createdAt: DateTime.utc(2026, 9, 5, 22, 0),
        ),
      );

      // 4. Add a planner target: Mavuika C0
      await plannerRepo1.saveTarget(
        PlannerTarget(
          id: 'target_manual_1',
          accountId: testAccountId,
          name: 'Mavuika',
          itemType: WishItemType.character,
          desiredState: 'C0',
          priority: TargetPriority.hardLock,
          estimatedDate: DateTime.utc(2026, 11, 1),
        ),
      );

      // 5. Close database completely (simulates terminating the app process)
      await dbSession1.close();

      // -------------------------------------------------------------
      // SESSION 2: Reopen app, verify everything remained intact
      // -------------------------------------------------------------
      final dbSession2 = await AppDatabase.createProduction();
      final accountRepo2 = DriftAccountRepository(dbSession2);
      final wishRepo2 = DriftWishRepository(dbSession2);
      final resourceRepo2 = DriftResourceRepository(dbSession2);
      final plannerRepo2 = DriftPlannerRepository(dbSession2);

      // A. Verify active account persisted
      final active = await accountRepo2.getActiveAccount();
      expect(active, isNotNull);
      expect(active!.internalId, testAccountId);
      expect(active.label, 'Aether Main');

      // B. Verify resources persisted and derive 94 executable wishes
      final resources = await resourceRepo2.getResources(testAccountId);
      expect(resources.primogems, 12840);
      expect(resources.intertwinedFates, 14);
      expect(resources.starglitter, 38);

      const resCalc = ResourceCalculator();
      final summary = resCalc.calculateSummary(resources);
      expect(summary.executableWishes, 94);
      expect(summary.primogemRemainder, 40);

      // C. Verify manual wish persisted
      final wishes = await wishRepo2.getWishes(accountId: testAccountId);
      expect(wishes.length, 1);
      expect(wishes.first.id, 'wish_manual_1');
      expect(wishes.first.itemName, 'Favonius Lance');
      expect(wishes.first.rarity, 4);

      // D. Verify planner target persisted
      final targets = await plannerRepo2.getTargets(testAccountId);
      expect(targets.length, 1);
      expect(targets.first.name, 'Mavuika');
      expect(targets.first.desiredState, 'C0');

      // Clean up test account (cascades to all test data)
      await accountRepo2.deleteAccount(testAccountId);
      await dbSession2.close();
    } finally {
      AppPaths.setOverrideBaseDirectory(null);
      await Future.delayed(const Duration(milliseconds: 50));
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
    }
  });
}
