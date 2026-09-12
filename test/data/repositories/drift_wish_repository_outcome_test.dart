import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/data/repositories/drift/drift_wish_repository.dart';
import 'package:gachy/data/database/mappers/database_mappers.dart';
import 'package:gachy/domain/models/account.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';
import 'package:gachy/domain/services/statistics_calculator.dart';

void main() {
  test('all read projections preserve featured status when prior weapon guarantee is unknown', () async {
    final database = AppDatabase.forTesting();
    addTearDown(database.close);
    final accounts = DriftAccountRepository(database);
    final wishes = DriftWishRepository(database);
    final pulledAt = DateTime.utc(2026, 7, 22, 3, 16, 13);

    await accounts.createAccount(
      Account(
        internalId: 'acc-weapon-outcome',
        uid: '689696072',
        server: 'America',
        label: 'Weapon outcome regression',
        createdAt: pulledAt,
        lastUsedAt: pulledAt,
      ),
    );
    await wishes.insertWish(
      Wish(
        id: 'wish-nocturne',
        accountId: 'acc-weapon-outcome',
        externalWishId: '1784689560000200972',
        time: pulledAt,
        itemName: 'Nocturno tras el Velo',
        itemType: WishItemType.weapon,
        rarity: 5,
        gachaType: '302',
        bannerType: BannerType.weaponEvent,
        source: WishSource.automatic,
        rawLang: 'es',
        pity: 45,
        createdAt: pulledAt,
      ),
    );

    final direct = (await wishes.getWishes(accountId: 'acc-weapon-outcome'))
        .single;
    final paged = (await wishes.getWishPage(
      accountId: 'acc-weapon-outcome',
      bannerType: BannerType.weaponEvent,
    )).items.single;
    final recent = (await wishes.getRecentFiveStars(
      accountId: 'acc-weapon-outcome',
    )).single;
    final streamed =
        (await wishes.watchWishes('acc-weapon-outcome').first).single;

    for (final projection in [direct, paged, recent, streamed]) {
      expect(projection.featuredStatus, FeaturedStatus.featured);
      expect(
        projection.acquisitionContext,
        AcquisitionContext.unknown,
        reason: 'The unseen prior guarantee must not be fabricated.',
      );
    }

    await wishes.updateWish(
      direct.copyWith(
        acquisitionContext: AcquisitionContext.nonGuaranteedFeatured,
      ),
    );

    final confirmedDirect = (await wishes.getWishes(
      accountId: 'acc-weapon-outcome',
    )).single;
    final confirmedPage = (await wishes.getWishPage(
      accountId: 'acc-weapon-outcome',
      bannerType: BannerType.weaponEvent,
    )).items.single;
    final confirmedRecent = (await wishes.getRecentFiveStars(
      accountId: 'acc-weapon-outcome',
    )).single;
    final confirmedStream =
        (await wishes.watchWishes('acc-weapon-outcome').first).single;

    for (final projection in [
      confirmedDirect,
      confirmedPage,
      confirmedRecent,
      confirmedStream,
    ]) {
      expect(projection.result, WishResult.featured);
      expect(
        projection.acquisitionContext,
        AcquisitionContext.nonGuaranteedFeatured,
        reason: 'The explicit answer must survive every read projection.',
      );
    }
  });

  test('first stream and paged reads never expose raw default pity values to analytics', () async {
    final database = AppDatabase.forTesting();
    addTearDown(database.close);
    final accounts = DriftAccountRepository(database);
    final repository = DriftWishRepository(database);
    final startedAt = DateTime.utc(2026, 1, 1);

    await accounts.createAccount(
      Account(
        internalId: 'acc-startup-pity',
        uid: '600000001',
        server: 'America',
        label: 'Startup pity regression',
        createdAt: startedAt,
        lastUsedAt: startedAt,
      ),
    );

    final rawWishes = <Wish>[];
    var sequence = 0;
    void addPull({String itemName = 'Cool Steel', int rarity = 3}) {
      sequence++;
      rawWishes.add(
        Wish(
          id: 'raw-$sequence',
          accountId: 'acc-startup-pity',
          externalWishId: sequence.toString().padLeft(20, '0'),
          time: startedAt.add(Duration(seconds: sequence)),
          itemName: itemName,
          itemType: rarity == 5 ? WishItemType.character : WishItemType.weapon,
          rarity: rarity,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: startedAt,
        ),
      );
    }

    for (var i = 0; i < 11; i++) {
      addPull();
    }
    addPull(itemName: 'Qiqi', rarity: 5);
    for (var i = 0; i < 80; i++) {
      addPull();
    }
    addPull(itemName: 'Skirk', rarity: 5);
    for (var i = 0; i < 6; i++) {
      addPull();
    }
    addPull(itemName: 'Skirk', rarity: 5);

    // Reproduce startup/import storage before enrichment: every row carries
    // SQLite's raw placeholder pity of 1.
    await database.wishDao.insertManyWishes(
      rawWishes.map((wish) => wish.toCompanion()).toList(),
    );

    final firstStreamValue = await repository
        .watchWishes('acc-startup-pity')
        .first;
    final streamFiveStars = firstStreamValue
        .where((wish) => wish.rarity == 5)
        .toList();
    expect(streamFiveStars.map((wish) => wish.pity), [12, 81, 7]);

    const calculator = StatisticsCalculator();
    final analytics = calculator.computeStatistics(firstStreamValue);
    expect(analytics.earliestFiveStar, 7);
    expect(analytics.latestFiveStar, 81);

    final page = await repository.getWishPage(
      accountId: 'acc-startup-pity',
      bannerType: BannerType.characterEvent,
      rarityFilter: 5,
    );
    expect(page.items.map((wish) => wish.pity), [7, 81, 12]);
  });

  test('rejects cross-game pull ownership before writing any row', () async {
    final database = AppDatabase.forTesting();
    addTearDown(database.close);
    final accounts = DriftAccountRepository(database);
    final repository = DriftWishRepository(database);
    final now = DateTime.utc(2026, 9, 12);

    await accounts.createAccount(
      Account(
        gameId: GameId.honkaiStarRail,
        internalId: 'account_hsr_800000001',
        uid: '800000001',
        server: 'America',
        label: 'HSR',
        createdAt: now,
        lastUsedAt: now,
      ),
    );

    await expectLater(
      repository.insertWish(
        Wish(
          gameId: GameId.zenlessZoneZero,
          id: 'pull_zzz_wrong-owner',
          accountId: 'account_hsr_800000001',
          externalWishId: '1800000000000000001',
          time: now,
          itemName: 'Test Agent',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '2',
          bannerType: BannerType.zzzExclusive,
          source: WishSource.automatic,
          pity: 0,
          createdAt: now,
        ),
      ),
      throwsStateError,
    );

    expect(
      await database.wishDao.getAllWishesAscending('account_hsr_800000001'),
      isEmpty,
    );
  });
}
