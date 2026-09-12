import 'dart:async';

import '../../../domain/games/game_id.dart';
import '../../../domain/models/account.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../mock_data.dart';

class MockAccountRepository implements AccountRepository {
  MockAccountRepository({List<Account>? initialAccounts, String? activeId})
    : _accounts = List.from(initialAccounts ?? MockData.initialAccounts),
      _activeId =
          activeId ??
          (initialAccounts == null
              ? 'acc_america_main'
              : initialAccounts.isEmpty
              ? ''
              : initialAccounts.first.internalId);

  final List<Account> _accounts;
  String _activeId;

  final _activeAccountController = StreamController<Account?>.broadcast();
  final _allAccountsController = StreamController<List<Account>>.broadcast();

  void _notifyActive() async {
    _activeAccountController.add(await getActiveAccount());
  }

  void _notifyAll() {
    _allAccountsController.add(List.unmodifiable(_accounts));
  }

  @override
  Stream<Account?> watchActiveAccount() async* {
    yield await getActiveAccount();
    yield* _activeAccountController.stream;
  }

  @override
  Stream<List<Account>> watchAllAccounts() async* {
    yield await getAllAccounts();
    yield* _allAccountsController.stream;
  }

  List<Account> getAllAccountsSync() {
    return List.unmodifiable(_accounts);
  }

  Account? getAccountByIdSync(String internalId) {
    try {
      return _accounts.firstWhere((a) => a.internalId == internalId);
    } catch (_) {
      return null;
    }
  }

  Account? getActiveAccountSync() {
    return getAccountByIdSync(_activeId);
  }

  @override
  Future<List<Account>> getAllAccounts() async {
    return getAllAccountsSync();
  }

  @override
  Future<Account?> getAccountById(String internalId) async {
    return getAccountByIdSync(internalId);
  }

  @override
  Future<Account?> getActiveAccount() async {
    return getActiveAccountSync();
  }

  @override
  Future<void> setActiveAccount(String internalId) async {
    _activeId = internalId;
    final idx = _accounts.indexWhere((a) => a.internalId == internalId);
    if (idx != -1) {
      _accounts[idx] = _accounts[idx].copyWith(lastUsedAt: DateTime.now());
    }
    _notifyActive();
  }

  @override
  Future<void> createAccount(Account account) async {
    if (_accounts.any(
      (existing) =>
          existing.gameId == account.gameId && existing.uid == account.uid,
    )) {
      throw StateError('An account with this UID already exists.');
    }
    _accounts.add(account);
    _notifyAll();
  }

  @override
  Future<void> updateAccount(Account account) async {
    final idx = _accounts.indexWhere((a) => a.internalId == account.internalId);
    if (idx != -1) {
      _accounts[idx] = account;
      _notifyAll();
      if (_activeId == account.internalId) {
        _notifyActive();
      }
    }
  }

  @override
  Future<void> deleteAccount(String internalId) async {
    _accounts.removeWhere((a) => a.internalId == internalId);
    if (_activeId == internalId && _accounts.isNotEmpty) {
      _activeId = _accounts.first.internalId;
      _notifyActive();
    }
    _notifyAll();
  }

  @override
  Future<Account?> getAccountByUid(
    String uid, {
    GameId gameId = GameId.genshinImpact,
  }) async {
    final norm = uid.trim();
    final idx = _accounts.indexWhere(
      (a) => a.gameId == gameId && a.uid.trim() == norm,
    );
    return idx != -1 ? _accounts[idx] : null;
  }
}
