import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/account.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../../data/repositories/drift/drift_account_repository.dart';
import '../../../data/database/database_provider.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return repositoryOrOverride(
    database: db,
    override: ref.watch(repositoryOverridesProvider)?.accounts,
    persistent: DriftAccountRepository.new,
  );
});

class AccountListNotifier extends Notifier<List<Account>> {
  @override
  List<Account> build() {
    final repo = ref.watch(accountRepositoryProvider);
    final sub = repo.watchAllAccounts().listen((list) {
      if (!ref.mounted) return;
      state = list;
    });
    ref.onDispose(sub.cancel);

    repo.getAllAccounts().then((list) {
      if (!ref.mounted) return;
      if (state.isEmpty && list.isNotEmpty) {
        state = list;
      }
    });
    return [];
  }

  Future<void> addAccount(Account account) async {
    await ref.read(accountRepositoryProvider).createAccount(account);
  }

  Future<void> deleteAccount(String internalId) async {
    await ref.read(accountRepositoryProvider).deleteAccount(internalId);
  }
}

final accountListProvider =
    NotifierProvider<AccountListNotifier, List<Account>>(
      AccountListNotifier.new,
    );

class ActiveAccountNotifier extends Notifier<Account?> {
  @override
  Account? build() {
    final repo = ref.watch(accountRepositoryProvider);
    final sub = repo.watchActiveAccount().listen((acc) {
      if (!ref.mounted) return;
      if (acc != null) {
        if (state != acc) {
          state = acc;
        }
      } else if (state != null) {
        state = null;
      }
    });
    ref.onDispose(sub.cancel);

    repo.getActiveAccount().then((acc) {
      if (!ref.mounted) return;
      if (acc != null && state == null) {
        state = acc;
      }
    });

    return ref.watch(repositoryOverridesProvider)?.initialActiveAccount;
  }

  Future<void> selectAccount(String internalId) async {
    final repo = ref.read(accountRepositoryProvider);
    await repo.setActiveAccount(internalId);
    if (!ref.mounted) return;
    final acc = await repo.getAccountById(internalId);
    if (!ref.mounted) return;
    if (acc != null) {
      state = acc;
    }
  }
}

final activeAccountProvider = NotifierProvider<ActiveAccountNotifier, Account?>(
  ActiveAccountNotifier.new,
);

/// Resolves the persisted account state before an empty-state screen is shown.
///
/// [activeAccountProvider] is reactive and intentionally starts with `null`;
/// this one-shot read distinguishes "SQLite is still loading" from "this is a
/// genuine first run with no account".
final activeAccountBootstrapProvider = FutureProvider<Account?>((ref) {
  return ref.watch(accountRepositoryProvider).getActiveAccount();
});

/// Derived active account ID that prevents redundant downstream rebuilds on initial load
final activeAccountIdProvider = Provider<String>((ref) {
  final account = ref.watch(activeAccountProvider);
  return account?.internalId ?? '';
});
