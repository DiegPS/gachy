import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/repositories/planner_repository.dart';
import '../../domain/repositories/resource_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/wish_repository.dart';
import '../../domain/models/account.dart';
import 'app_database.dart';

/// Riverpod provider for the central Drift AppDatabase instance.
/// In production, this is provided by main.dart with the native SQLite
/// AppDatabase.createProduction(). A missing override is a configuration error;
/// repositories must never silently expose demonstration data to real users.
final appDatabaseProvider = Provider<AppDatabase?>((ref) {
  return null;
});

/// Optional repository injection seam used by tests and the separate demo
/// entrypoint. Production never supplies a bundle, so mock implementations are
/// absent from the release dependency graph and therefore from its binary.
class RepositoryOverrides {
  final AccountRepository accounts;
  final BackupRepository backups;
  final PlannerRepository planner;
  final ResourceRepository resources;
  final SettingsRepository settings;
  final WishRepository wishes;
  final Account? initialActiveAccount;

  const RepositoryOverrides({
    required this.accounts,
    required this.backups,
    required this.planner,
    required this.resources,
    required this.settings,
    required this.wishes,
    this.initialActiveAccount,
  });
}

final repositoryOverridesProvider = Provider<RepositoryOverrides?>((ref) {
  return null;
});

Never _missingDatabase() => throw StateError(
  'AppDatabase was not provided and no explicit repository override exists.',
);

T repositoryOrOverride<T>({
  required AppDatabase? database,
  required T? override,
  required T Function(AppDatabase database) persistent,
}) {
  if (database != null) return persistent(database);
  if (override != null) return override;
  return _missingDatabase();
}

/// Live health info for the active database (used by Data & Backup screen)
final databaseHealthProvider = FutureProvider<DatabaseHealthInfo>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  if (db == null) {
    return const DatabaseHealthInfo(
      canOpen: false,
      schemaVersion: 1,
      databaseSizeBytes: 0,
      accountsCount: 0,
      wishesCount: 0,
    );
  }
  return db.getHealthInfo();
});
