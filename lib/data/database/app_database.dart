import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../core/paths/app_paths.dart';
import 'tables/accounts_table.dart';
import 'tables/wishes_table.dart';
import 'tables/resources_table.dart';
import 'tables/planner_targets_table.dart';
import 'tables/income_sources_table.dart';
import 'tables/import_sessions_table.dart';
import 'tables/settings_table.dart';
import 'tables/backup_records_table.dart';
import 'tables/ugc_records_table.dart';
import 'tables/weapon_fate_states_table.dart';
import 'tables/wish_sync_checkpoints_table.dart';
import 'tables/wish_sync_manifest_table.dart';
import 'tables/wish_auth_bindings_table.dart';

import 'daos/account_dao.dart';
import 'daos/wish_dao.dart';
import 'daos/resource_dao.dart';
import 'daos/planner_dao.dart';
import 'daos/import_session_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/backup_dao.dart';
import 'daos/ugc_record_dao.dart';
import 'daos/weapon_fate_dao.dart';
import 'daos/wish_sync_dao.dart';
import 'daos/wish_auth_binding_dao.dart';

part 'app_database.g.dart';

class DatabaseHealthInfo {
  final bool canOpen;
  final int schemaVersion;
  final int databaseSizeBytes;
  final int accountsCount;
  final int wishesCount;

  const DatabaseHealthInfo({
    required this.canOpen,
    required this.schemaVersion,
    required this.databaseSizeBytes,
    required this.accountsCount,
    required this.wishesCount,
  });
}

@DriftDatabase(
  tables: [
    AccountsTable,
    WishesTable,
    ResourcesTable,
    PlannerTargetsTable,
    IncomeSourcesTable,
    ImportSessionsTable,
    SettingsTable,
    BackupRecordsTable,
    UgcRecordsTable,
    WeaponFateStatesTable,
    WishSyncCheckpointsTable,
    WishSyncManifestTable,
    WishAuthBindingsTable,
  ],
  daos: [
    AccountDao,
    WishDao,
    ResourceDao,
    PlannerDao,
    ImportSessionDao,
    SettingsDao,
    BackupDao,
    UgcRecordDao,
    WeaponFateDao,
    WishSyncDao,
    WishAuthBindingDao,
  ],
)
// Fresh installations are created directly from the current table definitions;
// users never execute the historical upgrade chain. The upgrades below only
// preserve databases produced by earlier development builds (including the two
// real test accounts). This internal schema number is not the app version and is
// intentionally not presented as a user-facing implementation detail.
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Enable foreign keys constraint enforcement in SQLite
      await customStatement('PRAGMA foreign_keys = ON;');
      // WAL mode for non-blocking concurrent reads and resilient desktop operation
      await customStatement('PRAGMA journal_mode = WAL;');
      // NORMAL synchronous mode balances data safety and bulk write throughput
      await customStatement('PRAGMA synchronous = NORMAL;');

      // Isolated Miliastra / UGC table
      await customStatement('''
            CREATE TABLE IF NOT EXISTS ugc_records (
              id TEXT NOT NULL PRIMARY KEY,
              uid TEXT NOT NULL,
              schedule_id TEXT NOT NULL,
              item_type TEXT NOT NULL,
              item_id TEXT NOT NULL,
              item_name TEXT NOT NULL,
              rank_type TEXT NOT NULL,
              time_utc INTEGER NOT NULL,
              original_local_time TEXT NOT NULL,
              op_gacha_type TEXT NOT NULL,
              timezone INTEGER NOT NULL,
              lang TEXT,
              raw_extensions_json TEXT,
              created_at INTEGER NOT NULL
            );
          ''');
    },
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // 1. Add canonical columns to planner_targets
        await m.addColumn(
          plannerTargetsTable,
          plannerTargetsTable.currentCopies,
        );
        await m.addColumn(
          plannerTargetsTable,
          plannerTargetsTable.desiredCopies,
        );
        await m.addColumn(
          plannerTargetsTable,
          plannerTargetsTable.availableFrom,
        );
        await m.addColumn(plannerTargetsTable, plannerTargetsTable.deadline);
        await m.addColumn(plannerTargetsTable, plannerTargetsTable.dateSource);
        await m.addColumn(plannerTargetsTable, plannerTargetsTable.needsReview);

        // 2. Add confidence column to income_sources
        await m.addColumn(incomeSourcesTable, incomeSourcesTable.confidence);

        // 3. Semantic backfill of existing legacy planner_targets
        final rows = await customSelect(
          'SELECT id, item_type, desired_state, estimated_date FROM planner_targets;',
        ).get();

        for (final row in rows) {
          final id = row.read<String>('id');
          final itemType = row.read<String>('item_type');
          final desiredState = row
              .read<String>('desired_state')
              .toUpperCase()
              .trim();
          final estDate = row.read<DateTime>('estimated_date');

          // Phase 4.0.2 Semantic Invariant:
          // The v1 schema did NOT store the user's current ownership count.
          // Deriving desiredCopies (e.g. C2 -> 3) but asserting currentCopies = 0 without review
          // would falsely assume the user was unowned (budgeting 3 copies when they may own C0/C1).
          // We set currentCopies = 0 as a conservative technical placeholder and MANDATE
          // needsReview = true so the user explicitly confirms their actual current ownership.
          int current = 0;
          int desired = 1;
          const bool needsReview = true;

          if (itemType == 'character') {
            if (desiredState.startsWith('C')) {
              final numPart = int.tryParse(desiredState.substring(1));
              if (numPart != null && numPart >= 0 && numPart <= 6) {
                desired = numPart + 1;
              }
            }
          } else if (itemType == 'weapon') {
            if (desiredState.startsWith('R')) {
              final numPart = int.tryParse(desiredState.substring(1));
              if (numPart != null && numPart >= 1 && numPart <= 5) {
                desired = numPart;
              }
            }
          }

          final deadline = estDate;
          final availableFrom = estDate.subtract(const Duration(days: 21));

          await customUpdate(
            'UPDATE planner_targets SET current_copies = ?, desired_copies = ?, available_from = ?, deadline = ?, date_source = ?, needs_review = ? WHERE id = ?;',
            variables: [
              Variable<int>(current),
              Variable<int>(desired),
              Variable<DateTime>(availableFrom),
              Variable<DateTime>(deadline),
              const Variable<String>('estimated'),
              Variable<bool>(needsReview),
              Variable<String>(id),
            ],
          );
        }

        // 4. Semantic backfill for existing income_sources
        await customStatement(
          "UPDATE income_sources SET confidence = CASE "
          "WHEN category = 'Subscription' OR name LIKE '%Welkin%' THEN 'recurring_user_enabled' "
          "WHEN category = 'Dailies' OR name LIKE '%Commissions%' THEN 'recurring_user_enabled' "
          "WHEN category = 'Events' OR frequency = 'per_patch' THEN 'estimated' "
          "ELSE 'recurring_user_enabled' END;",
        );
      }

      if (from < 3) {
        // Migration 2 -> 3: Create isolated table for Miliastra Wonderland / UGC records
        await m.createTable(ugcRecordsTable);
      }

      if (from < 4) {
        // Migration 3 -> 4: Add rawLang to wishes and sourceLang to import_sessions.
        // Authentic legacy provenance: rows predate language tracking, so they remain NULL.
        await m.addColumn(wishesTable, wishesTable.rawLang);

        final importSessionsCheck = await customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='import_sessions';",
        ).get();
        if (importSessionsCheck.isNotEmpty) {
          await m.addColumn(
            importSessionsTable,
            importSessionsTable.sourceLang,
          );
        }
      }

      if (from < 5) {
        // Migration 4 -> 5 (Phase 5.5 Final Provenance Correction):
        // Remove synthetic 'es' backfill ONLY from provably legacy cohorts
        // (wishes with null import_session_id or from the known pre-tracking sessions).
        // Authentic captured raw_lang = 'es' from genuine imports MUST NOT be wiped.
        const legacySessionIds = [
          'import_session_1788671618448',
          'import_session_1788706274616',
          'import_session_1788740964475',
        ];
        final quotedLegacyIds = legacySessionIds.map((id) => "'$id'").join(',');

        await customStatement('''
              UPDATE wishes
              SET raw_lang = NULL
              WHERE raw_lang = 'es'
                AND (
                  import_session_id IS NULL
                  OR import_session_id IN ($quotedLegacyIds)
                  OR import_session_id LIKE 'legacy_%'
                  OR created_at < 1788745000
                );
            ''');

        final importSessionsCheck = await customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='import_sessions';",
        ).get();
        if (importSessionsCheck.isNotEmpty) {
          await customStatement('''
                UPDATE import_sessions
                SET source_lang = NULL
                WHERE source_lang = 'es'
                  AND (id IN ($quotedLegacyIds) OR id LIKE 'legacy_%');
              ''');
        }
      }

      if (from < 6) {
        // Capturing Radiance cannot be reconstructed from the wish API:
        // persist the user's observation of the pink animation separately
        // from the ordinary featured/guaranteed result.
        await m.addColumn(wishesTable, wishesTable.radianceResolution);
      }

      if (from < 7) {
        final settingsCheck = await customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='settings';",
        ).get();
        if (settingsCheck.isEmpty) {
          await m.createTable(settingsTable);
        } else {
          await m.addColumn(settingsTable, settingsTable.themeMode);
        }
      }

      if (from < 8) {
        await m.createTable(weaponFateStatesTable);
      }

      if (from < 9) {
        await m.createTable(wishSyncCheckpointsTable);
        await m.createTable(wishSyncManifestTable);
      }

      if (from == 9) {
        // Schema 9 shipped internally before durable gap evidence was added.
        // Keep every checkpoint and extend it in place so existing users do
        // not lose history or fall back to a full traversal on every launch.
        await m.addColumn(
          wishSyncCheckpointsTable,
          wishSyncCheckpointsTable.unresolvedGapDigest,
        );
        await m.addColumn(
          wishSyncCheckpointsTable,
          wishSyncCheckpointsTable.unresolvedGapCount,
        );
      }
      if (from < 11) {
        await m.createTable(wishAuthBindingsTable);
      }
    },
  );

  /// Production database constructor configured for the native Windows AppData path
  static Future<AppDatabase> createProduction({bool isDemo = false}) async {
    final dbFile = await AppPaths.getDatabaseFile(isDemo: isDemo);
    if (!await dbFile.parent.exists()) {
      await dbFile.parent.create(recursive: true);
    }
    return AppDatabase(NativeDatabase(dbFile));
  }

  /// In-memory database factory for isolated, rapid unit tests
  factory AppDatabase.forTesting({bool logStatements = false}) {
    return AppDatabase(NativeDatabase.memory(logStatements: logStatements));
  }

  /// Inspects SQLite database health and metrics
  Future<DatabaseHealthInfo> getHealthInfo() async {
    try {
      final accounts = await accountDao.getAllAccounts();
      final totalWishes = await (selectOnly(
        wishesTable,
      )..addColumns([wishesTable.id.count()])).getSingle();
      final wishesCount = totalWishes.read(wishesTable.id.count()) ?? 0;

      int sizeBytes = 0;
      try {
        sizeBytes = await AppPaths.getDatabaseStorageFootprintBytes();
      } catch (_) {}

      return DatabaseHealthInfo(
        canOpen: true,
        schemaVersion: schemaVersion,
        databaseSizeBytes: sizeBytes,
        accountsCount: accounts.length,
        wishesCount: wishesCount,
      );
    } catch (_) {
      return DatabaseHealthInfo(
        canOpen: false,
        schemaVersion: schemaVersion,
        databaseSizeBytes: 0,
        accountsCount: 0,
        wishesCount: 0,
      );
    }
  }

  /// Runs real SQLite PRAGMA integrity_check
  Future<String> verifyIntegrity() async {
    try {
      final row = await customSelect('PRAGMA integrity_check;').getSingle();
      return row.data.values.first?.toString() ?? 'ok';
    } catch (e) {
      return 'Error: $e';
    }
  }

  /// Runs real SQLite VACUUM to defragment and reclaim free pages
  Future<void> vacuumDatabase() async {
    await customStatement('VACUUM;');
  }
}
