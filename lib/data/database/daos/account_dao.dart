import 'package:drift/drift.dart';

import '../../../domain/games/game_id.dart';
import '../app_database.dart';
import '../tables/accounts_table.dart';
import '../tables/settings_table.dart';

part 'account_dao.g.dart';

@DriftAccessor(tables: [AccountsTable, SettingsTable])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.db);

  Future<List<AccountEntry>> getAllAccounts() => select(accountsTable).get();

  Stream<List<AccountEntry>> watchAllAccounts() =>
      select(accountsTable).watch();

  Future<AccountEntry?> getAccountById(String id) =>
      (select(accountsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<AccountEntry?> getAccountByUid(
    String uid, {
    GameId gameId = GameId.genshinImpact,
  }) =>
      (select(accountsTable)..where(
            (t) =>
                t.gameId.equals(gameId.storageKey) & t.uid.equals(uid.trim()),
          ))
          .getSingleOrNull();

  Future<AccountEntry?> getActiveAccount() async {
    final settings = await (select(
      settingsTable,
    )..where((t) => t.id.equals('global'))).getSingleOrNull();
    if (settings?.lastActiveAccountId != null) {
      final acc = await getAccountById(settings!.lastActiveAccountId!);
      if (acc != null) return acc;
    }
    // Fallback: most recently used valid account
    return (select(accountsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<AccountEntry?> watchActiveAccount() {
    // Watch both accounts and settings tables to re-emit whenever active account changes
    return customSelect(
      'SELECT 1',
      readsFrom: {accountsTable, settingsTable},
    ).watch().asyncMap((_) => getActiveAccount()).distinct();
  }

  Future<void> setActiveAccount(String internalId) async {
    await transaction(() async {
      // Update lastUsedAt on account
      await (update(
        accountsTable,
      )..where((t) => t.id.equals(internalId))).write(
        AccountsTableCompanion(lastUsedAt: Value(DateTime.now().toUtc())),
      );
      // Persist in settings
      await _upsertLastActiveAccount(internalId);
    });
  }

  Future<void> insertAccount(AccountsTableCompanion companion) =>
      into(accountsTable).insert(companion);

  Future<void> updateAccount(AccountsTableCompanion companion) =>
      update(accountsTable).replace(companion);

  Future<void> deleteAccount(String internalId) async {
    await transaction(() async {
      await (delete(accountsTable)..where((t) => t.id.equals(internalId))).go();
      final settings = await (select(
        settingsTable,
      )..where((t) => t.id.equals('global'))).getSingleOrNull();
      if (settings?.lastActiveAccountId == internalId) {
        final remaining =
            await (select(accountsTable)
                  ..orderBy([(t) => OrderingTerm.desc(t.lastUsedAt)])
                  ..limit(1))
                .getSingleOrNull();
        await _upsertLastActiveAccount(remaining?.id);
      }
    });
  }

  /// Records the active account without touching other settings. If this
  /// creates the settings row, the language follows Windows instead of the
  /// table's legacy 'en' default.
  Future<void> _upsertLastActiveAccount(String? accountId) =>
      into(settingsTable).insert(
        SettingsTableCompanion(
          id: const Value('global'),
          language: const Value('system'),
          lastActiveAccountId: Value(accountId),
        ),
        onConflict: DoUpdate(
          (_) => SettingsTableCompanion(lastActiveAccountId: Value(accountId)),
        ),
      );
}
