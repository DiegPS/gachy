import '../games/game_id.dart';
import '../models/account.dart';

abstract interface class AccountRepository {
  Future<List<Account>> getAllAccounts();

  Stream<List<Account>> watchAllAccounts();

  Future<Account?> getAccountById(String internalId);

  Future<Account?> getActiveAccount();

  Stream<Account?> watchActiveAccount();

  Future<void> setActiveAccount(String internalId);

  Future<void> createAccount(Account account);

  Future<void> updateAccount(Account account);

  Future<void> deleteAccount(String internalId);

  Future<Account?> getAccountByUid(
    String uid, {
    GameId gameId = GameId.genshinImpact,
  });
}
