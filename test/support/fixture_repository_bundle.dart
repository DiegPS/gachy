import 'package:wish_tracker/data/database/database_provider.dart';
import 'package:wish_tracker/data/repositories/mock/mock_account_repository.dart';
import 'package:wish_tracker/data/repositories/mock/mock_backup_repository.dart';
import 'package:wish_tracker/data/repositories/mock/mock_planner_repository.dart';
import 'package:wish_tracker/data/repositories/mock/mock_resource_repository.dart';
import 'package:wish_tracker/data/repositories/mock/mock_settings_repository.dart';
import 'package:wish_tracker/data/repositories/mock/mock_wish_repository.dart';

/// Creates an isolated fixture graph for a single test container.
///
/// Keeping this factory under `test/` ensures production entrypoints never
/// import the mock repositories or their sample account data.
RepositoryOverrides createFixtureRepositoryBundle({bool empty = false}) {
  final accounts = MockAccountRepository(
    initialAccounts: empty ? const [] : null,
  );
  return RepositoryOverrides(
    accounts: accounts,
    backups: MockBackupRepository(),
    planner: MockPlannerRepository(),
    resources: MockResourceRepository(),
    settings: MockSettingsRepository(),
    wishes: MockWishRepository(),
    initialActiveAccount: accounts.getActiveAccountSync(),
  );
}
