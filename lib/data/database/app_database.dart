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
// Gachy 1.0 starts from one canonical schema. Previous product databases and
// pre-release database formats are intentionally not discovered or migrated.
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Enable foreign keys constraint enforcement in SQLite
      await customStatement('PRAGMA foreign_keys = ON;');
      // WAL mode for non-blocking concurrent reads and resilient desktop operation
      await customStatement('PRAGMA journal_mode = WAL;');
      // NORMAL synchronous mode balances data safety and bulk write throughput
      await customStatement('PRAGMA synchronous = NORMAL;');
    },
    onCreate: (m) async {
      await m.createAll();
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

  /// Throws unless the currently committed database is structurally valid and
  /// every declared foreign key is satisfied.
  Future<void> verifyCommittedState() async {
    final integrity = await customSelect('PRAGMA integrity_check;').getSingle();
    final result = integrity.data.values.first?.toString();
    if (result != 'ok') {
      throw StateError('SQLite integrity check failed: $result');
    }
    final violations = await customSelect('PRAGMA foreign_key_check;').get();
    if (violations.isNotEmpty) {
      throw StateError(
        'SQLite foreign-key verification found ${violations.length} violation(s).',
      );
    }
    final crossGamePulls = await customSelect('''
      SELECT COUNT(*) AS count
      FROM wishes AS w
      INNER JOIN accounts AS a ON a.id = w.account_id
      WHERE w.game_id <> a.game_id
    ''').getSingle();
    final mismatchCount = crossGamePulls.read<int>('count');
    if (mismatchCount > 0) {
      throw StateError(
        'SQLite contains $mismatchCount pull record(s) assigned to the wrong game.',
      );
    }
  }

  /// Flushes WAL frames into the main database file.
  ///
  /// Normal operation uses a passive checkpoint so active readers are never
  /// interrupted. Graceful application shutdown uses [truncate] to also reduce
  /// the WAL to zero bytes after every frame has been persisted.
  Future<({int busy, int logFrames, int checkpointedFrames})> checkpointWal({
    bool truncate = false,
  }) async {
    final mode = truncate ? 'TRUNCATE' : 'PASSIVE';
    final row = await customSelect('PRAGMA wal_checkpoint($mode);').getSingle();
    return (
      busy: row.read<int>('busy'),
      logFrames: row.read<int>('log'),
      checkpointedFrames: row.read<int>('checkpointed'),
    );
  }

  /// Runs real SQLite VACUUM to defragment and reclaim free pages
  Future<void> vacuumDatabase() async {
    await customStatement('VACUUM;');
  }
}
