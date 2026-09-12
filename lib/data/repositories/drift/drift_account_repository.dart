import '../../../domain/games/game_id.dart';
import '../../../domain/models/account.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../database/app_database.dart';
import '../../database/mappers/database_mappers.dart';

class DriftAccountRepository implements AccountRepository {
  final AppDatabase _db;

  DriftAccountRepository(this._db);

  @override
  Future<List<Account>> getAllAccounts() async {
    final entries = await _db.accountDao.getAllAccounts();
    return entries.map((e) => e.toDomain()).toList();
  }

  @override
  Stream<List<Account>> watchAllAccounts() {
    return _db.accountDao.watchAllAccounts().map(
      (list) => list.map((e) => e.toDomain()).toList(),
    );
  }

  @override
  Future<Account?> getAccountById(String internalId) async {
    final entry = await _db.accountDao.getAccountById(internalId);
    return entry?.toDomain();
  }

  @override
  Future<Account?> getActiveAccount() async {
    final entry = await _db.accountDao.getActiveAccount();
    return entry?.toDomain();
  }

  @override
  Stream<Account?> watchActiveAccount() {
    return _db.accountDao.watchActiveAccount().map((e) => e?.toDomain());
  }

  @override
  Future<void> setActiveAccount(String internalId) async {
    await _db.accountDao.setActiveAccount(internalId);
  }

  @override
  Future<void> createAccount(Account account) async {
    await _db.accountDao.insertAccount(account.toCompanion());
  }

  @override
  Future<void> updateAccount(Account account) async {
    await _db.accountDao.updateAccount(account.toCompanion());
  }

  @override
  Future<void> deleteAccount(String internalId) async {
    await _db.accountDao.deleteAccount(internalId);
  }

  @override
  Future<Account?> getAccountByUid(
    String uid, {
    GameId gameId = GameId.genshinImpact,
  }) async {
    final entry = await _db.accountDao.getAccountByUid(uid, gameId: gameId);
    return entry?.toDomain();
  }
}
