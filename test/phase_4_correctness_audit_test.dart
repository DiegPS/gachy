import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_planner_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_resource_repository.dart';
import 'package:wish_tracker/domain/models/account.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/income_source.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/planner_state_machine.dart';
import 'package:wish_tracker/domain/models/planner_target.dart';
import 'package:wish_tracker/domain/models/resource_state.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/planner_engine.dart';
import 'package:wish_tracker/domain/services/probability_assumption_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('PHASE 4.0.1: PLANNER CORRECTNESS & INTEGRATION AUDIT', () {
    const engine = PlannerEngine();
    final fixedNow = DateTime.utc(2026, 9, 6, 12, 0);

    // =========================================================================
    // TEST 1: DRIFT SCHEMA V1 -> V2 MIGRATION WITH SEMANTIC BACKFILL
    // =========================================================================
    group('1. Drift SQLite Schema v1 -> v2 Migration & Semantic Backfill', () {
      late Directory tempDir;
      late File dbFile;

      setUp(() async {
        tempDir = await Directory.systemTemp.createTemp(
          'wish_tracker_mig_audit_',
        );
        dbFile = File(p.join(tempDir.path, 'v1_test.db'));
      });

      tearDown(() async {
        try {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        } catch (_) {}
      });

      test('Upgrades schema v1 to v2 and correctly backfills canonical copies, dates, and confidence', () async {
        // Step 1: Create a raw SQLite database adhering to schema version 1
        final rawDb = raw_sqlite.sqlite3.open(dbFile.path);

        rawDb.execute('''
          CREATE TABLE accounts (
            id TEXT NOT NULL PRIMARY KEY,
            uid TEXT NOT NULL,
            server TEXT NOT NULL,
            nickname TEXT,
            custom_label TEXT,
            created_at INTEGER NOT NULL,
            last_used_at INTEGER NOT NULL
          );

          CREATE TABLE planner_targets (
            id TEXT NOT NULL PRIMARY KEY,
            account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
            name TEXT NOT NULL,
            item_type TEXT NOT NULL,
            desired_state TEXT NOT NULL,
            priority TEXT NOT NULL,
            estimated_date INTEGER NOT NULL,
            order_index INTEGER NOT NULL DEFAULT 0,
            note TEXT NOT NULL DEFAULT '',
            enabled INTEGER NOT NULL DEFAULT 1,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );

          CREATE TABLE income_sources (
            id TEXT NOT NULL PRIMARY KEY,
            account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
            name TEXT NOT NULL,
            amount INTEGER NOT NULL,
            frequency TEXT NOT NULL,
            start_date INTEGER NOT NULL,
            end_date INTEGER NOT NULL,
            is_enabled INTEGER NOT NULL DEFAULT 1,
            category TEXT NOT NULL DEFAULT 'General',
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          );

          CREATE TABLE wishes (
            id TEXT NOT NULL PRIMARY KEY,
            account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
            external_wish_id TEXT,
            time INTEGER NOT NULL,
            item_name TEXT NOT NULL,
            item_id INTEGER,
            item_type TEXT NOT NULL,
            rarity INTEGER NOT NULL,
            gacha_type TEXT NOT NULL,
            banner_type TEXT NOT NULL,
            banner_name TEXT,
            source TEXT NOT NULL,
            import_session_id TEXT,
            pity INTEGER NOT NULL,
            result TEXT NOT NULL,
            previous_five_star_name TEXT,
            wishes_since_previous_five_star INTEGER,
            created_at INTEGER NOT NULL
          );

          CREATE TABLE resources (
            account_id TEXT NOT NULL PRIMARY KEY REFERENCES accounts(id) ON DELETE CASCADE,
            primogems INTEGER NOT NULL DEFAULT 0,
            intertwined_fates INTEGER NOT NULL DEFAULT 0,
            acquaint_fates INTEGER NOT NULL DEFAULT 0,
            starglitter INTEGER NOT NULL DEFAULT 0,
            genesis_crystals INTEGER NOT NULL DEFAULT 0,
            updated_at INTEGER NOT NULL
          );

          CREATE TABLE import_sessions (
            id TEXT NOT NULL PRIMARY KEY,
            account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
            source TEXT NOT NULL,
            started_at INTEGER NOT NULL,
            completed_at INTEGER,
            total_wishes_found INTEGER NOT NULL DEFAULT 0,
            new_wishes_imported INTEGER NOT NULL DEFAULT 0,
            duplicate_wishes INTEGER NOT NULL DEFAULT 0,
            conflicts_detected INTEGER NOT NULL DEFAULT 0,
            status TEXT NOT NULL DEFAULT 'in_progress',
            error_message TEXT
          );

          CREATE TABLE settings (
            key TEXT NOT NULL PRIMARY KEY,
            value TEXT NOT NULL
          );

          CREATE TABLE backup_records (
            id TEXT NOT NULL PRIMARY KEY,
            file_name TEXT NOT NULL,
            file_path TEXT NOT NULL,
            file_size_bytes INTEGER NOT NULL,
            backup_type TEXT NOT NULL,
            trigger_reason TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            is_verified INTEGER NOT NULL DEFAULT 1
          );

          PRAGMA user_version = 1;
        ''');

        // Insert legacy data
        final accId = 'acc_mig_test';
        final nowEpoch =
            DateTime.utc(2026, 9, 1).millisecondsSinceEpoch ~/ 1000;
        final target1DateEpoch =
            DateTime.utc(2026, 10, 1).millisecondsSinceEpoch ~/ 1000;
        final target2DateEpoch =
            DateTime.utc(2026, 10, 15).millisecondsSinceEpoch ~/ 1000;
        final target3DateEpoch =
            DateTime.utc(2026, 11, 1).millisecondsSinceEpoch ~/ 1000;
        final target4DateEpoch =
            DateTime.utc(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;

        rawDb.execute('''
          INSERT INTO accounts VALUES ('$accId', '600000001', 'America', 'Traveler', 'Main', $nowEpoch, $nowEpoch);

          -- Target 1: Character with desiredState 'C2' -> should become desiredCopies: 3 (C2 is 3rd copy)
          INSERT INTO planner_targets VALUES ('t_char_c2', '$accId', 'Vesna', 'character', 'C2', 'hard_lock', $target1DateEpoch, 0, '', 1, $nowEpoch, $nowEpoch);

          -- Target 2: Character with desiredState 'C0' -> should become desiredCopies: 1 (C0 is 1st copy)
          INSERT INTO planner_targets VALUES ('t_char_c0', '$accId', 'Colombina', 'character', 'C0', 'optional', $target2DateEpoch, 1, '', 1, $nowEpoch, $nowEpoch);

          -- Target 3: Weapon with desiredState 'R3' -> should become desiredCopies: 3
          INSERT INTO planner_targets VALUES ('t_weap_r3', '$accId', 'Signature Bow', 'weapon', 'R3', 'hard_lock', $target3DateEpoch, 2, '', 1, $nowEpoch, $nowEpoch);

          -- Target 4: Corrupt / unparseable desiredState 'INVALID' -> should be flagged needsReview: true
          INSERT INTO planner_targets VALUES ('t_invalid', '$accId', 'Mystery Item', 'character', 'CORRUPTED', 'hard_lock', $target4DateEpoch, 3, '', 1, $nowEpoch, $nowEpoch);

          -- Income Sources:
          INSERT INTO income_sources VALUES ('inc_welkin', '$accId', 'Blessing of the Welkin Moon', 90, 'daily', $nowEpoch, $target1DateEpoch, 1, 'Subscription', $nowEpoch, $nowEpoch);
          INSERT INTO income_sources VALUES ('inc_commissions', '$accId', 'Daily Commissions', 60, 'daily', $nowEpoch, $target1DateEpoch, 1, 'Dailies', $nowEpoch, $nowEpoch);
          INSERT INTO income_sources VALUES ('inc_event', '$accId', 'Flagship Event 5.6', 1000, 'per_patch', $nowEpoch, $target1DateEpoch, 1, 'Events', $nowEpoch, $nowEpoch);
        ''');
        rawDb.dispose();

        // Step 2: Open database with Drift AppDatabase (which runs schemaVersion: 2 migration)
        final db = AppDatabase(NativeDatabase(dbFile));
        final plannerRepo = DriftPlannerRepository(db);

        // Verify that Drift successfully upgraded to the current schema.
        expect(db.schemaVersion, 11);

        // Step 3: Verify semantic backfill on Planner Targets
        final targets = await plannerRepo.getTargets(accId);
        expect(targets.length, 4);

        final t1 = targets.firstWhere((t) => t.id == 't_char_c2');
        expect(t1.name, 'Vesna');
        expect(
          t1.currentCopies,
          0,
          reason: 'Legacy C2 had no currentCopies, defaults to technical placeholder 0',
        );
        expect(
          t1.desiredCopies,
          3,
          reason: 'Legacy C2 semantically backfilled to desiredCopies: 3',
        );
        expect(t1.copiesNeeded, 3);
        expect(
          t1.needsReview,
          isTrue,
          reason: 'Legacy C2 did not record current ownership; mandates needsReview',
        );
        expect(t1.dateSource, TargetDateSource.estimated);
        expect(t1.deadline, DateTime.utc(2026, 10, 1));
        expect(
          t1.availableFrom,
          DateTime.utc(2026, 10, 1).subtract(const Duration(days: 21)),
        );

        final t2 = targets.firstWhere((t) => t.id == 't_char_c0');
        expect(t2.currentCopies, 0);
        expect(
          t2.desiredCopies,
          1,
          reason: 'Legacy C0 semantically backfilled to desiredCopies: 1',
        );
        expect(t2.copiesNeeded, 1);
        expect(
          t2.needsReview,
          isTrue,
          reason: 'Legacy C0 did not record current ownership; mandates needsReview',
        );

        final t3 = targets.firstWhere((t) => t.id == 't_weap_r3');
        expect(t3.currentCopies, 0);
        expect(
          t3.desiredCopies,
          3,
          reason: 'Legacy R3 semantically backfilled to desiredCopies: 3',
        );
        expect(t3.copiesNeeded, 3);
        expect(
          t3.needsReview,
          isTrue,
          reason: 'Legacy R3 did not record current ownership; mandates needsReview',
        );

        final t4 = targets.firstWhere((t) => t.id == 't_invalid');
        expect(
          t4.needsReview,
          isTrue,
          reason: 'Unparseable legacy desiredState must flag needsReview',
        );

        // Step 4: Verify semantic backfill on Income Sources
        final incomes = await plannerRepo.getIncomeSources(accId);
        expect(incomes.length, 3);

        final incWelkin = incomes.firstWhere((i) => i.id == 'inc_welkin');
        expect(incWelkin.confidence, IncomeConfidence.recurringUserEnabled);

        final incDailies = incomes.firstWhere((i) => i.id == 'inc_commissions');
        expect(incDailies.confidence, IncomeConfidence.recurringUserEnabled);

        final incEvent = incomes.firstWhere((i) => i.id == 'inc_event');
        expect(incEvent.confidence, IncomeConfidence.estimated);

        await db.close();
      }, skip: 'Obsolete pre-release migration; Wishi 1.0 starts at schema 1.');
    });

    // =========================================================================
    // TEST 2: STRICT PMF NORMALIZATION & BOUNDED SUPPORT
    // =========================================================================
    group('2. Discrete PMF Strict Normalization and Finite Support Bounds', () {
      const profile = ProbabilityAssumptionProfile();

      test('Character banner PMF sums strictly to 1.0 ± 10^-9 across all pity states with support ending at 90 - P', () {
        const testPities = [0, 1, 54, 73, 74, 89];

        for (final pity in testPities) {
          final pmf = profile.computeSingleFiveStarPmf(
            isWeapon: false,
            currentPity: pity,
          );

          final maxExpectedPulls = 90 - pity;
          expect(
            pmf.length,
            maxExpectedPulls + 1,
            reason: 'PMF array length must equal (90 - $pity) + 1',
          );

          // Pull 0 must have zero probability
          expect(pmf[0], 0.0, reason: 'Pulls index 0 must be 0.0');

          // Sum of probabilities across remaining support 1..maxExpectedPulls must equal 1.0
          double sum = 0.0;
          for (int k = 1; k <= maxExpectedPulls; k++) {
            sum += pmf[k];
            expect(pmf[k], greaterThanOrEqualTo(0.0));
          }
          expect(
            (sum - 1.0).abs(),
            lessThan(1e-9),
            reason:
                'Character PMF at pity $pity must sum strictly to 1.0, got $sum',
          );

          // At hard pity threshold (pity 89), next pull must have probability 1.0
          if (pity == 89) {
            expect(
              pmf[1],
              1.0,
              reason: 'At pity 89, remaining pull 1 must have probability 1.0',
            );
          }
        }
      });

      test('Weapon banner PMF sums strictly to 1.0 ± 10^-9 across all pity states with support ending at 80 - P', () {
        const testPities = [0, 40, 62, 63, 79];

        for (final pity in testPities) {
          final pmf = profile.computeSingleFiveStarPmf(
            isWeapon: true,
            currentPity: pity,
          );

          final maxExpectedPulls = 80 - pity;
          expect(
            pmf.length,
            maxExpectedPulls + 1,
            reason: 'PMF array length must equal (80 - $pity) + 1',
          );

          expect(pmf[0], 0.0, reason: 'Pulls index 0 must be 0.0');

          double sum = 0.0;
          for (int k = 1; k <= maxExpectedPulls; k++) {
            sum += pmf[k];
            expect(pmf[k], greaterThanOrEqualTo(0.0));
          }
          expect(
            (sum - 1.0).abs(),
            lessThan(1e-9),
            reason:
                'Weapon PMF at pity $pity must sum strictly to 1.0, got $sum',
          );

          if (pity == 79) {
            expect(
              pmf[1],
              1.0,
              reason: 'At weapon pity 79, remaining pull 1 must have probability 1.0',
            );
          }
        }
      });
    });

    // =========================================================================
    // TEST 3: HEAVY-TAIL DISTRIBUTION ASYMMETRY & UNCLAMPED QUANTILE PRESERVATION
    // =========================================================================
    group('3. Heavy-Tail Asymmetry and Unclamped Statistics Preservation', () {
      test('Synthetic heavy-tail PMF where Expected > P80 preserves exact statistics without artificial clamping', () {
        // Construct a synthetic heavy-tail PMF:
        // 85% probability of acquiring at pull 1 (e.g. lucky early hit)
        // 15% probability of acquiring at pull 100 (extreme rare tail event)
        final heavyTailPmf = List<double>.filled(101, 0.0);
        heavyTailPmf[1] = 0.85;
        heavyTailPmf[100] = 0.15;

        final cdf = ProbabilityAssumptionProfile.cdfFromPmf(heavyTailPmf);

        // At pull 1, CDF is 0.85 >= 0.80, so 80th percentile is 1
        final p80 = ProbabilityAssumptionProfile.quantileFromCdf(cdf, 0.80);
        expect(
          p80,
          1,
          reason: 'CDF at 1 is 0.85 >= 0.80, so P80 quantile must be 1',
        );

        // At pull 100, CDF is 1.00 >= 0.95, so 95th percentile is 100
        final p95 = ProbabilityAssumptionProfile.quantileFromCdf(cdf, 0.95);
        expect(
          p95,
          100,
          reason: 'CDF reaches 0.95 only at 100, so P95 must be 100',
        );

        // Expected pulls: (1 * 0.85) + (100 * 0.15) = 0.85 + 15.0 = 15.85
        final expPulls = ProbabilityAssumptionProfile.expectedFromPmf(
          heavyTailPmf,
        );
        expect((expPulls - 15.85).abs(), lessThan(1e-9));

        // CRITICAL INVARIANT: In heavy-tail distributions, Expected (15.85) is much greater than P80 (1)
        expect(
          expPulls,
          greaterThan(p80.toDouble()),
          reason: 'Heavy tail distribution must preserve Expected > P80 without clamping',
        );
      });

      test('High-pity character target preserves un-clamped mathematical expectation and quantiles', () {
        final target = PlannerTarget(
          id: 't_high_pity',
          accountId: 'acc1',
          name: 'Vesna',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );

        // Character at pity 73, guaranteed next
        final pulls = engine.calculatePullsForTarget(
          target: target,
          characterState: const CharacterPlannerState(
            currentPity: 73,
            guaranteeState: GuaranteeState.guaranteed,
          ),
          weaponState: const WeaponPlannerState(currentPity: 0),
        );

        // Max remaining pulls = 90 - 73 = 17
        expect(pulls.worstCase, 17);
        // Under soft pity starting at 74 (which is pull 1 here), expected is ~4-5 pulls
        expect(pulls.expected, inInclusiveRange(3, 8));
        expect(pulls.safe, inInclusiveRange(pulls.expected, pulls.worstCase));
        expect(pulls.badLuck, inInclusiveRange(pulls.safe, pulls.worstCase));
        expect(pulls.worstCaseProbability, 1.0);
      });
    });

    // =========================================================================
    // TEST 4: STATE-DEPENDENT RADIANCE BRANCHING & CERTAINTY PROFILES
    // =========================================================================
    group(
      '4. State-Dependent Radiance Branching & Explicit Probability Certainty',
      () {
        const profile = ProbabilityAssumptionProfile();

        test('Derives correct promo probability and certainty enum per RadiancePlannerState', () {
          // 1. Guaranteed state
          const stateGuaranteed = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.guaranteed,
          );
          expect(profile.promoProbabilityFor(stateGuaranteed), 1.0);
          expect(
            profile.promoProbabilityCertaintyFor(stateGuaranteed),
            ProbabilityCertainty.exactGuaranteed,
          );

          // 2. RadianceGuaranteedNextEligible
          const stateRadianceEligible = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceGuaranteedNextEligible(),
          );
          expect(profile.promoProbabilityFor(stateRadianceEligible), 1.0);
          expect(
            profile.promoProbabilityCertaintyFor(stateRadianceEligible),
            ProbabilityCertainty.exactGuaranteed,
          );

          // 3. RadianceKnownSequence step 1 -> 0.75
          const stateSeq1 = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceKnownSequence(1),
          );
          expect(profile.promoProbabilityFor(stateSeq1), 0.75);
          expect(
            profile.promoProbabilityCertaintyFor(stateSeq1),
            ProbabilityCertainty.stateModelDerived,
          );

          // 4. RadianceKnownSequence step 2 -> 1.0
          const stateSeq2 = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceKnownSequence(2),
          );
          expect(profile.promoProbabilityFor(stateSeq2), 1.0);
          expect(
            profile.promoProbabilityCertaintyFor(stateSeq2),
            ProbabilityCertainty.stateModelDerived,
          );

          // 5. RadianceNormal -> 0.55
          const stateNormal = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceNormal(),
          );
          expect(profile.promoProbabilityFor(stateNormal), 0.55);
          expect(
            profile.promoProbabilityCertaintyFor(stateNormal),
            ProbabilityCertainty.stateModelDerived,
          );

          // 6. RadianceHistoryUnknown -> Conservative unboosted baseline 0.50 (NEVER 0.55)
          const stateUnknown = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceHistoryUnknown(),
          );
          expect(
            profile.promoProbabilityFor(stateUnknown),
            0.50,
            reason: 'Unknown history must default to conservative unboosted baseline 0.50, never fabricated 0.55',
          );
          expect(
            profile.promoProbabilityCertaintyFor(stateUnknown),
            ProbabilityCertainty.assumptionBaseline,
          );
        });

        test('ONE SHOT simulation under RadianceHistoryUnknown uses 0.50 / 0.50 branch weights with assumptionBaseline metadata', () {
          final oneShotTarget = PlannerTarget(
            id: 't_one_shot_unknown',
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
            currentResources: const ResourceState(primogems: 16000),
            characterPity: const BannerPityInfo(
              bannerType: BannerType.characterEvent,
              currentPity: 0,
              fourStarPity: 0,
              guaranteeState: GuaranteeState.notGuaranteed,
              radianceState: RadianceState.unknown,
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

          final result = sim.targetResults.first;
          expect(
            result.probabilityCertainty,
            ProbabilityCertainty.assumptionBaseline,
          );

          final branches = result.stateDistributionAfter.branches;
          expect(branches.length, 2);

          final winBranch = branches.firstWhere(
            (b) => b.branchName == 'promo_won',
          );
          final lossBranch = branches.firstWhere(
            (b) => b.branchName == 'lost_50_50_guaranteed_next',
          );

          expect(
            (winBranch.probability - 0.50).abs(),
            lessThan(1e-9),
            reason: 'Unknown radiance history must evaluate branch win probability as exactly 0.50',
          );
          expect(
            (lossBranch.probability - 0.50).abs(),
            lessThan(1e-9),
            reason: 'Unknown radiance history must evaluate branch loss probability as exactly 0.50',
          );
        });

        test('Alternative community empirical profile replaces Radiance rates and alters PlannerEngine simulation weights without domain changes', () {
          const customProfile = ProbabilityAssumptionProfile(
            profileId: 'community_empirical_v2_synthetic',
            modelVersion: '2.0.0-synthetic',
            radianceNormalRate: 0.52,
            radianceSequence1Rate: 0.70,
            radianceSequence2Rate: 0.98,
            radianceUnknownBaselineRate: 0.50,
          );
          const customEngine = PlannerEngine(profile: customProfile);

          const stateSeq1 = CharacterPlannerState(
            currentPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceKnownSequence(1),
          );
          expect(customProfile.promoProbabilityFor(stateSeq1), 0.70);
          expect(
            customProfile.promoProbabilityCertaintyFor(stateSeq1),
            ProbabilityCertainty.stateModelDerived,
          );

          final target = PlannerTarget(
            id: 't_one_shot_custom',
            accountId: 'acc1',
            name: 'Vesna',
            itemType: WishItemType.character,
            currentCopies: 0,
            desiredCopies: 1,
            priority: TargetPriority.oneShot,
            availableFrom: fixedNow,
            deadline: fixedNow.add(const Duration(days: 20)),
          );

          final sim = customEngine.evaluatePlan(
            targets: [target],
            currentResources: const ResourceState(primogems: 16000),
            characterPity: const BannerPityInfo(
              bannerType: BannerType.characterEvent,
              currentPity: 0,
              fourStarPity: 0,
              guaranteeState: GuaranteeState.notGuaranteed,
              radianceState: RadianceState.known,
              radianceCount: 1,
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

          final branches =
              sim.targetResults.first.stateDistributionAfter.branches;
          final winBranch = branches.firstWhere(
            (b) => b.branchName == 'promo_won',
          );
          final lossBranch = branches.firstWhere(
            (b) => b.branchName == 'lost_50_50_guaranteed_next',
          );

          expect(
            (winBranch.probability - 0.70).abs(),
            lessThan(1e-9),
            reason: 'Custom profile sequence 1 probability (0.70) must propagate to win branch',
          );
          expect(
            (lossBranch.probability - 0.30).abs(),
            lessThan(1e-9),
            reason: 'Custom profile sequence 1 loss probability (0.30) must propagate to loss branch',
          );
        });
      },
    );

    // =========================================================================
    // TEST 5: BRANCH-CONDITIONED QUEUE PMF MIXTURE (EXACT JOINT PMF)
    // =========================================================================
    group('5. Branch-Conditioned Queue Tree Mixture & Joint PMF Analytical Comparison', () {
      test('ONE_SHOT -> HARD_LOCK mixed distribution exactly matches analytical weighted sum', () {
        final target1 = PlannerTarget(
          id: 't1_one_shot',
          accountId: 'acc1',
          name: 'Target 1',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.oneShot,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
          orderIndex: 0,
        );

        final target2 = PlannerTarget(
          id: 't2_hard_lock',
          accountId: 'acc1',
          name: 'Target 2',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow.add(const Duration(days: 21)),
          deadline: fixedNow.add(const Duration(days: 42)),
          orderIndex: 1,
        );

        final sim = engine.evaluatePlan(
          targets: [target1, target2],
          currentResources: const ResourceState(primogems: 50000),
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 0,
            fourStarPity: 0,
            guaranteeState: GuaranteeState.notGuaranteed,
            radianceState: RadianceState.normal,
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

        expect(sim.targetResults.length, 2);

        // Analytical validation:
        // Target 1 under RadianceNormal has pWin = 0.55, pLoss = 0.45.
        // Branch 1 (pWin = 0.55): Target 2 faces guaranteeState: notGuaranteed.
        // Branch 2 (pLoss = 0.45): Target 2 faces guaranteeState: guaranteed.
        final charStateNotGuar = const CharacterPlannerState(
          currentPity: 0,
          guaranteeState: GuaranteeState.notGuaranteed,
        );
        final charStateGuar = const CharacterPlannerState(
          currentPity: 0,
          guaranteeState: GuaranteeState.guaranteed,
        );
        const weaponState = WeaponPlannerState(currentPity: 0);

        final pmfTarget2IfWin = engine.computeTargetPmf(
          target: target2,
          characterState: charStateNotGuar,
          weaponState: weaponState,
        );

        final pmfTarget2IfLoss = engine.computeTargetPmf(
          target: target2,
          characterState: charStateGuar,
          weaponState: weaponState,
        );

        final expectedMixedPmf = ProbabilityAssumptionProfile.mixPmfs([
          (weight: 0.55, pmf: pmfTarget2IfWin),
          (weight: 0.45, pmf: pmfTarget2IfLoss),
        ]);

        final expectedPullsAnalytical =
            ProbabilityAssumptionProfile.expectedFromPmf(expectedMixedPmf)
                .round();

        // The simulation's Target 2 pullsNeeded.expected must equal the analytical mixture
        final t2Result = sim.targetResults[1];
        expect(
          t2Result.pullsNeeded.expected,
          expectedPullsAnalytical,
          reason: 'Target 2 expected pulls must match analytical mixture of branches',
        );

        // Sum of probability mass in mixture must strictly be 1.0
        double mixSum = expectedMixedPmf.fold(0.0, (a, b) => a + b);
        expect((mixSum - 1.0).abs(), lessThan(1e-9));
      });

      test('ONE_SHOT -> ONE_SHOT -> HARD_LOCK expands state tree with total weight conservation 1.0', () {
        final t1 = PlannerTarget(
          id: 't1',
          accountId: 'acc1',
          name: 'C1',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.oneShot,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 10)),
          orderIndex: 0,
        );
        final t2 = PlannerTarget(
          id: 't2',
          accountId: 'acc1',
          name: 'C2',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.oneShot,
          availableFrom: fixedNow.add(const Duration(days: 11)),
          deadline: fixedNow.add(const Duration(days: 20)),
          orderIndex: 1,
        );
        final t3 = PlannerTarget(
          id: 't3',
          accountId: 'acc1',
          name: 'C3',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow.add(const Duration(days: 21)),
          deadline: fixedNow.add(const Duration(days: 30)),
          orderIndex: 2,
        );

        final sim = engine.evaluatePlan(
          targets: [t1, t2, t3],
          currentResources: const ResourceState(primogems: 60000),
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

        expect(sim.targetResults.length, 3);
        final finalBranches =
            sim.targetResults.last.stateDistributionAfter.branches;

        // Verify total probability across all tree branches equals 1.0
        final totalTreeWeight = finalBranches.fold<double>(
          0.0,
          (sum, b) => sum + b.probability,
        );
        expect(
          (totalTreeWeight - 1.0).abs(),
          lessThan(1e-9),
          reason: 'State tree branch probabilities must sum strictly to 1.0',
        );
      });
    });

    // =========================================================================
    // TEST 6: RESOURCE LEDGER REMAINDER CONSERVATION ACROSS INTERVALS
    // =========================================================================
    group('6. ResourceLedger Remainder-Preserving Currency Conservation', () {
      test('Accrues income and deducts pulls preserving remainder primogems (0..159) without floor truncation loss', () {
        // Initial state: 100 primogems (0 wishes executable, 100 remainder)
        var ledger = ResourceLedger(
          primogems: 100,
          intertwinedFates: 0,
          starglitter: 0,
          lastSimulationInstant: fixedNow,
        );

        expect(ledger.executableWishes, 0);
        expect(ledger.primogemRemainder, 100);

        // Interval 1: Accrue 60 primogems (1 day of dailies) -> 160 primogems = 1 executable wish, 0 remainder
        final dailySource = IncomeSource(
          id: 'inc_daily',
          name: 'Commissions',
          amount: 60,
          frequency: IncomeFrequency.daily,
          startDate: fixedNow,
          endDate: fixedNow.add(const Duration(days: 30)),
          isEnabled: true,
        );

        ledger = ledger.accrueIncome([
          dailySource,
        ], fixedNow.add(const Duration(days: 1)));
        expect(ledger.primogems, 160);
        expect(ledger.executableWishes, 1);
        expect(ledger.primogemRemainder, 0);

        // Deduct 1 pull: primogems should decrease from 160 to 0
        ledger = ledger.spendPulls(1);
        expect(ledger.primogems, 0);
        expect(ledger.executableWishes, 0);
        expect(ledger.primogemRemainder, 0);
        expect(ledger.cumulativePullsSpent, 1);

        // Interval 2: Accrue 3 days of dailies (180 primogems)
        // 180 primogems = 1 wish + 20 remainder primogems
        ledger = ledger.accrueIncome([
          dailySource,
        ], fixedNow.add(const Duration(days: 4)));
        expect(ledger.primogems, 180);
        expect(ledger.executableWishes, 1);
        expect(
          ledger.primogemRemainder,
          20,
          reason: 'Remainder primogems must be preserved exactly as 20 without floor truncation',
        );
      });

      test('Multi-currency spending respects strict priority: Fates -> Primogems -> Starglitter', () {
        final ledger = ResourceLedger(
          primogems: 320, // 2 wishes (0 remainder)
          intertwinedFates: 5, // 5 wishes
          starglitter: 15, // 3 wishes (at 5 per wish)
          includeStarglitterConversion: true,
          lastSimulationInstant: DateTime.utc(2026, 9, 6),
        );

        expect(ledger.executableWishes, 10); // 5 + 2 + 3 = 10 wishes

        // Spend 6 wishes:
        // Priority 1: Consumes all 5 Fates -> 0 Fates remain (1 wish still needed)
        // Priority 2: Consumes 1 wish (160 primogems) -> 160 primogems remain (0 wishes needed)
        // Priority 3: 0 wishes needed from Starglitter -> 15 Starglitter remains
        final updated = ledger.spendPulls(6);

        expect(updated.intertwinedFates, 0);
        expect(updated.primogems, 160);
        expect(updated.starglitter, 15);
        expect(updated.executableWishes, 4); // 0 + 1 + 3 = 4 wishes
        expect(updated.cumulativePullsSpent, 6);
      });
    });

    // =========================================================================
    // TEST 7: INTERVAL-SCHEDULING CHRONOLOGY FEASIBILITY
    // =========================================================================
    group('7. Interval-Scheduling Chronology Feasibility', () {
      test('Pairwise precedence check rejects target queue with inverted deadlines', () {
        final targetA = PlannerTarget(
          id: 'tA',
          accountId: 'acc1',
          name: 'October Banner',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: DateTime.utc(2026, 10, 1),
          deadline: DateTime.utc(2026, 10, 21),
          orderIndex: 0,
        );

        final targetB = PlannerTarget(
          id: 'tB',
          accountId: 'acc1',
          name: 'September Banner',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: DateTime.utc(2026, 9, 1),
          deadline: DateTime.utc(2026, 9, 21),
          orderIndex: 1,
        );

        // If ordered [targetA, targetB]: targetB deadline (Sep 21) is before targetA starts (Oct 1)
        final scheduleInverted = computeFeasibleChronologySchedule([
          targetA,
          targetB,
        ], now: fixedNow);
        expect(scheduleInverted.isValid, isFalse);
        expect(
          scheduleInverted.conflictMessage,
          contains('expires before preceding target'),
        );

        // If ordered properly [targetB, targetA]: schedule is valid
        final scheduleProper = computeFeasibleChronologySchedule([
          targetB,
          targetA,
        ], now: fixedNow);
        expect(scheduleProper.isValid, isTrue);
        expect(scheduleProper.executionTimes.length, 2);
        expect(
          scheduleProper.executionTimes[0].isBefore(
                scheduleProper.executionTimes[1],
              ) ||
              scheduleProper.executionTimes[0].isAtSameMomentAs(
                scheduleProper.executionTimes[1],
              ),
          isTrue,
        );
      });

      test('Backward latest-execution schedule permits feasible overlapping banner intervals', () {
        // Target A: Phase 1 (Sep 1 to Sep 30)
        // Target B: Sub-event (Sep 10 to Sep 15)
        // Order [Target A, Target B]: Target B deadline is Sep 15.
        // Backward schedule: t_B = Sep 15. t_A = min(Sep 30, Sep 15) = Sep 15.
        // Since Sep 15 is >= Sep 1 (target A availableFrom), this schedule IS FEASIBLE!
        final targetA = PlannerTarget(
          id: 'tA',
          accountId: 'acc1',
          name: 'Phase 1 Character',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: DateTime.utc(2026, 9, 1),
          deadline: DateTime.utc(2026, 9, 30),
          orderIndex: 0,
        );

        final targetB = PlannerTarget(
          id: 'tB',
          accountId: 'acc1',
          name: 'Mid-Phase Weapon',
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: DateTime.utc(2026, 9, 10),
          deadline: DateTime.utc(2026, 9, 15),
          orderIndex: 1,
        );

        final schedule = computeFeasibleChronologySchedule([
          targetA,
          targetB,
        ], now: DateTime.utc(2026, 9, 1));

        expect(schedule.isValid, isTrue);
        expect(schedule.executionTimes[0], DateTime.utc(2026, 9, 15));
        expect(schedule.executionTimes[1], DateTime.utc(2026, 9, 15));
      });
    });

    // =========================================================================
    // TEST 8: WEAPON FATE POINT CANONICAL IDENTITY & BANNER INSTANCE SCOPE
    // =========================================================================
    group('8. Weapon Fate Point Canonical Identity & Banner Instance Scope', () {
      test('Fate Point guarantee requires triple canonical identity (fatePoints, canonicalItemId, bannerInstanceId) across all 5 regression cases', () {
        const canonicalBowId = '15509'; // Thundering Pulse canonical ID
        const activeBannerInstance = '302_5.5_phase1';

        // Base state: Fate Point = 1 for canonical item '15509' on active banner '302_5.5_phase1'
        const weaponState = WeaponPlannerState(
          currentPity: 20,
          fatePoints: 1,
          isCurrentBannerScope: true,
          epitomizedTargetItemId: canonicalBowId,
          currentWeaponBannerInstanceId: activeBannerInstance,
          selectedWeaponName: 'Thundering Pulse',
        );

        // Case 1: Same display name alias with different canonicalItemId -> NO guarantee (worstCase = 140)
        final target1SameNameDiffId = PlannerTarget(
          id: 'w_case1',
          accountId: 'acc1',
          name: 'Thundering Pulse',
          canonicalItemId: '99999_fake_alias',
          bannerInstanceId: activeBannerInstance,
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );
        expect(
          weaponState.hasFatePointGuaranteeFor(
            targetCanonicalItemId: target1SameNameDiffId.canonicalItemId,
            targetBannerInstanceId: target1SameNameDiffId.bannerInstanceId,
            targetWeaponName: target1SameNameDiffId.name,
          ),
          isFalse,
          reason: 'Display name match with different canonical ID must NEVER grant guarantee',
        );
        final pulls1 = engine.calculatePullsForTarget(
          target: target1SameNameDiffId,
          weaponState: weaponState,
        );
        expect(pulls1.worstCase, 140);

        // Case 2: Different canonicalItemId (e.g. Mistsplitter '13509') -> NO guarantee (worstCase = 140)
        final target2DiffItem = PlannerTarget(
          id: 'w_case2',
          accountId: 'acc1',
          name: 'Mistsplitter Reforged',
          canonicalItemId: '13509',
          bannerInstanceId: activeBannerInstance,
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );
        expect(
          weaponState.hasFatePointGuaranteeFor(
            targetCanonicalItemId: target2DiffItem.canonicalItemId,
            targetBannerInstanceId: target2DiffItem.bannerInstanceId,
            targetWeaponName: target2DiffItem.name,
          ),
          isFalse,
        );
        final pulls2 = engine.calculatePullsForTarget(
          target: target2DiffItem,
          weaponState: weaponState,
        );
        expect(pulls2.worstCase, 140);

        // Case 3: Same canonicalItemId but different bannerInstanceId (e.g. rerun banner '302_5.8_phase2') -> NO guarantee (worstCase = 140)
        final target3DiffBanner = PlannerTarget(
          id: 'w_case3',
          accountId: 'acc1',
          name: 'Thundering Pulse',
          canonicalItemId: canonicalBowId,
          bannerInstanceId: '302_5.8_phase2',
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );
        expect(
          weaponState.hasFatePointGuaranteeFor(
            targetCanonicalItemId: target3DiffBanner.canonicalItemId,
            targetBannerInstanceId: target3DiffBanner.bannerInstanceId,
            targetWeaponName: target3DiffBanner.name,
          ),
          isFalse,
          reason:
              'Fate points do not carry over across different banner instances',
        );
        final pulls3 = engine.calculatePullsForTarget(
          target: target3DiffBanner,
          weaponState: weaponState,
        );
        expect(pulls3.worstCase, 140);

        // Case 4: Same canonicalItemId & bannerInstanceId, but isCurrentBannerScope == false (expired banner) -> NO guarantee (worstCase = 140)
        const weaponStateExpired = WeaponPlannerState(
          currentPity: 20,
          fatePoints: 1,
          isCurrentBannerScope: false,
          epitomizedTargetItemId: canonicalBowId,
          currentWeaponBannerInstanceId: activeBannerInstance,
          selectedWeaponName: 'Thundering Pulse',
        );
        final target4ExpiredScope = PlannerTarget(
          id: 'w_case4',
          accountId: 'acc1',
          name: 'Thundering Pulse',
          canonicalItemId: canonicalBowId,
          bannerInstanceId: activeBannerInstance,
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );
        expect(
          weaponStateExpired.hasFatePointGuaranteeFor(
            targetCanonicalItemId: target4ExpiredScope.canonicalItemId,
            targetBannerInstanceId: target4ExpiredScope.bannerInstanceId,
            targetWeaponName: target4ExpiredScope.name,
          ),
          isFalse,
          reason: 'Expired banner scope resets fate point guarantees',
        );
        final pulls4 = engine.calculatePullsForTarget(
          target: target4ExpiredScope,
          weaponState: weaponStateExpired,
        );
        expect(pulls4.worstCase, 140);

        // Case 5: Correct canonicalItemId + correct bannerInstanceId + isCurrentBannerScope + fatePoints == 1 -> GUARANTEED (worstCase = 80 - 20 = 60)
        final target5Matching = PlannerTarget(
          id: 'w_case5',
          accountId: 'acc1',
          name: 'Thundering Pulse',
          canonicalItemId: canonicalBowId,
          bannerInstanceId: activeBannerInstance,
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: fixedNow,
          deadline: fixedNow.add(const Duration(days: 20)),
        );
        expect(
          weaponState.hasFatePointGuaranteeFor(
            targetCanonicalItemId: target5Matching.canonicalItemId,
            targetBannerInstanceId: target5Matching.bannerInstanceId,
            targetWeaponName: target5Matching.name,
          ),
          isTrue,
        );
        final pulls5 = engine.calculatePullsForTarget(
          target: target5Matching,
          weaponState: weaponState,
        );
        expect(
          pulls5.worstCase,
          60,
          reason: 'Guaranteed next 5★ weapon on active banner costs at most 80 - pity (60 pulls)',
        );
      });
    });

    // =========================================================================
    // TEST 9: DETERMINISTIC PROCESS RESTART TEST WITH INJECTED NOW
    // =========================================================================
    group('9. Deterministic Process Restart Acceptance Test', () {
      late Directory tempDir;
      late File dbFile;

      setUp(() async {
        tempDir = await Directory.systemTemp.createTemp(
          'wish_tracker_restart_audit_',
        );
        dbFile = File(p.join(tempDir.path, 'restart_test.db'));
      });

      tearDown(() async {
        try {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        } catch (_) {}
      });

      test('SQLite database teardown and reload produces bit-for-bit identical projection under injected now', () async {
        const accId = 'acc_restart_audit';
        final initialNow = DateTime.utc(2026, 9, 6, 12, 0);

        // Step 1: Initialize first DB instance on disk and populate data
        final db1 = AppDatabase(NativeDatabase(dbFile));
        final accountRepo1 = DriftAccountRepository(db1);
        final plannerRepo1 = DriftPlannerRepository(db1);
        final resourceRepo1 = DriftResourceRepository(db1);

        await accountRepo1.createAccount(
          Account(
            internalId: accId,
            uid: '600000002',
            server: 'America',
            label: 'Restart Test Account',
            createdAt: initialNow,
            lastUsedAt: initialNow,
          ),
        );

        await resourceRepo1.saveResources(
          accId,
          const ResourceState(
            primogems: 16000, // 100 wishes
            intertwinedFates: 10,
          ),
        );

        final t1 = PlannerTarget(
          id: 'target_1',
          accountId: accId,
          name: 'Vesna',
          itemType: WishItemType.character,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.hardLock,
          availableFrom: initialNow,
          deadline: initialNow.add(const Duration(days: 20)),
          orderIndex: 0,
        );

        final t2 = PlannerTarget(
          id: 'target_2',
          accountId: accId,
          name: 'Signature Weapon',
          itemType: WishItemType.weapon,
          currentCopies: 0,
          desiredCopies: 1,
          priority: TargetPriority.optional,
          availableFrom: initialNow.add(const Duration(days: 21)),
          deadline: initialNow.add(const Duration(days: 42)),
          orderIndex: 1,
        );

        await plannerRepo1.saveTarget(t1);
        await plannerRepo1.saveTarget(t2);

        final dailyComm = IncomeSource(
          id: 'inc_dailies',
          name: 'Daily Commissions',
          amount: 60,
          frequency: IncomeFrequency.daily,
          startDate: initialNow,
          endDate: initialNow.add(const Duration(days: 50)),
          isEnabled: true,
          confidence: IncomeConfidence.recurringUserEnabled,
        );
        await plannerRepo1.saveIncomeSource(accId, dailyComm);

        // Evaluate plan with instance 1
        final loadedTargets1 = await plannerRepo1.getTargets(accId);
        final loadedResources1 = await resourceRepo1.getResources(accId);
        final loadedIncomes1 = await plannerRepo1.getIncomeSources(accId);

        final sim1 = engine.evaluatePlan(
          targets: loadedTargets1,
          currentResources: loadedResources1,
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 25,
            fourStarPity: 3,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 10,
            fourStarPity: 1,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: loadedIncomes1,
          now: initialNow,
        );

        // Close and completely dispose db1
        await db1.close();

        // Step 2: Open fresh DB instance 2 from the exact same disk file
        final db2 = AppDatabase(NativeDatabase(dbFile));
        final plannerRepo2 = DriftPlannerRepository(db2);
        final resourceRepo2 = DriftResourceRepository(db2);

        final loadedTargets2 = await plannerRepo2.getTargets(accId);
        final loadedResources2 = await resourceRepo2.getResources(accId);
        final loadedIncomes2 = await plannerRepo2.getIncomeSources(accId);

        final sim2 = engine.evaluatePlan(
          targets: loadedTargets2,
          currentResources: loadedResources2,
          characterPity: const BannerPityInfo(
            bannerType: BannerType.characterEvent,
            currentPity: 25,
            fourStarPity: 3,
            guaranteeState: GuaranteeState.notGuaranteed,
          ),
          weaponPity: const BannerPityInfo(
            bannerType: BannerType.weaponEvent,
            currentPity: 10,
            fourStarPity: 1,
            guaranteeState: GuaranteeState.unknown,
          ),
          incomeSources: loadedIncomes2,
          now: initialNow, // Injected identical now
        );

        await db2.close();

        // Step 3: Verify bit-for-bit identical projection
        expect(sim2.targetResults.length, sim1.targetResults.length);
        expect(sim2.totalCurrentWishes, sim1.totalCurrentWishes);
        expect(
          sim2.totalProjectedIncomeWishes,
          sim1.totalProjectedIncomeWishes,
        );
        expect(sim2.totalAvailableWishes, sim1.totalAvailableWishes);
        expect(
          sim2.totalWorstCaseWishesNeeded,
          sim1.totalWorstCaseWishesNeeded,
        );
        expect(sim2.totalExpectedWishesNeeded, sim1.totalExpectedWishesNeeded);
        expect(sim2.queueSafePulls, sim1.queueSafePulls);
        expect(sim2.queueBadLuckPulls, sim1.queueBadLuckPulls);
        expect(sim2.overallPlanVerdict, sim1.overallPlanVerdict);

        for (int i = 0; i < sim1.targetResults.length; i++) {
          final r1 = sim1.targetResults[i];
          final r2 = sim2.targetResults[i];

          expect(r2.target.id, r1.target.id);
          expect(r2.feasibility, r1.feasibility);
          expect(r2.shortfall, r1.shortfall);
          expect(r2.shortfallExpected, r1.shortfallExpected);
          expect(r2.pullsNeeded.expected, r1.pullsNeeded.expected);
          expect(r2.pullsNeeded.safe, r1.pullsNeeded.safe);
          expect(r2.pullsNeeded.badLuck, r1.pullsNeeded.badLuck);
          expect(r2.pullsNeeded.worstCase, r1.pullsNeeded.worstCase);
          expect(
            r2.cumulativeWishesNeededWorstCase,
            r1.cumulativeWishesNeededWorstCase,
          );
          expect(r2.cumulativeExpectedPulls, r1.cumulativeExpectedPulls);
          expect(r2.verdictTitle, r1.verdictTitle);
          expect(r2.probabilityCertainty, r1.probabilityCertainty);
        }
      });
    });
  });
}
