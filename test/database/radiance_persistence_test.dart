import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/account.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';

void main() {
  test('Radiance confirmation survives repository recalculation', () async {
    final database = AppDatabase.forTesting();
    addTearDown(database.close);
    final accounts = DriftAccountRepository(database);
    final wishes = DriftWishRepository(database);
    final createdAt = DateTime.utc(2026, 1, 1);

    await accounts.createAccount(
      Account(
        internalId: 'acc-radiance',
        uid: '600000036',
        server: 'America',
        label: 'Radiance test',
        createdAt: createdAt,
        lastUsedAt: createdAt,
      ),
    );

    Wish fiveStar(String id, String name, DateTime time) => Wish(
      id: id,
      accountId: 'acc-radiance',
      externalWishId: 'hoyo-$id',
      time: time,
      itemName: name,
      itemType: WishItemType.character,
      rarity: 5,
      gachaType: '301',
      bannerType: BannerType.characterEvent,
      source: WishSource.automatic,
      pity: 1,
      createdAt: time,
    );

    await wishes.insertMany([
      fiveStar('1', 'Mona', DateTime.utc(2026, 1, 1)),
      fiveStar('2', 'Varesa', DateTime.utc(2026, 1, 2)),
      fiveStar('3', 'Jean', DateTime.utc(2026, 2, 1)),
      fiveStar('4', 'Colombina', DateTime.utc(2026, 2, 2)),
      fiveStar('5', 'Odette', DateTime.utc(2026, 8, 25)),
    ]);

    var stored = await wishes.getWishes(accountId: 'acc-radiance', limit: 100);
    var odette = stored.firstWhere((wish) => wish.id == '5');
    expect(odette.radianceResolution, RadianceResolution.possible);

    await wishes.updateWish(
      odette.copyWith(radianceResolution: RadianceResolution.confirmed),
    );
    stored = await wishes.getWishes(accountId: 'acc-radiance', limit: 100);
    odette = stored.firstWhere((wish) => wish.id == '5');

    expect(odette.radianceResolution, RadianceResolution.confirmed);
    final raw = await database
        .customSelect("SELECT radiance_resolution FROM wishes WHERE id = '5'")
        .getSingle();
    expect(raw.read<String>('radiance_resolution'), 'confirmed');
  });
}
