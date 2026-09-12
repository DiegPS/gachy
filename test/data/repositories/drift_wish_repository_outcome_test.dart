import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/database/app_database.dart';
import 'package:gachy/data/repositories/drift/drift_account_repository.dart';
import 'package:gachy/data/repositories/drift/drift_wish_repository.dart';
import 'package:gachy/domain/models/account.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/wish.dart';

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
}
