import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/models/account.dart';

void main() {
  late AppDatabase database;
  late DriftAccountRepository accounts;

  setUp(() {
    database = AppDatabase.forTesting();
    accounts = DriftAccountRepository(database);
  });

  tearDown(() => database.close());

  test('the same UID is isolated by game namespace', () async {
    expect(database.schemaVersion, 1);

    const uid = '123456789';
    final createdAt = DateTime.utc(2026, 9, 12);
    await accounts.createAccount(
      Account(
        gameId: GameId.genshinImpact,
        internalId: const GameAccountKey(
          gameId: GameId.genshinImpact,
          uid: uid,
        ).internalId,
        uid: uid,
        server: 'China (Official)',
        label: 'Genshin',
        createdAt: createdAt,
        lastUsedAt: createdAt,
      ),
    );
    await accounts.createAccount(
      Account(
        gameId: GameId.honkaiStarRail,
        internalId: const GameAccountKey(
          gameId: GameId.honkaiStarRail,
          uid: uid,
        ).internalId,
        uid: uid,
        server: 'Reserved test namespace',
        label: 'Future adapter',
        createdAt: createdAt,
        lastUsedAt: createdAt,
      ),
    );

    expect((await accounts.getAllAccounts()), hasLength(2));
    expect((await accounts.getAccountByUid(uid))!.gameId, GameId.genshinImpact);
    expect(
      (await accounts.getAccountByUid(
        uid,
        gameId: GameId.honkaiStarRail,
      ))!.gameId,
      GameId.honkaiStarRail,
    );
  });

  test('auth fingerprints are isolated by game namespace', () async {
    const fingerprint = 'same-hash-for-isolation-test';
    final validatedAt = DateTime.utc(2026, 9, 12);
    await database.wishAuthBindingDao.remember(
      fingerprint: fingerprint,
      uid: '100000001',
      validatedAt: validatedAt,
    );
    await database.wishAuthBindingDao.remember(
      gameId: GameId.zenlessZoneZero,
      fingerprint: fingerprint,
      uid: '100000002',
      validatedAt: validatedAt,
    );

    expect(await database.wishAuthBindingDao.fingerprintsForUid('100000001'), {
      fingerprint,
    });
    expect(
      await database.wishAuthBindingDao.fingerprintsForUid(
        '100000002',
        gameId: GameId.zenlessZoneZero,
      ),
      {fingerprint},
    );
  });
}
