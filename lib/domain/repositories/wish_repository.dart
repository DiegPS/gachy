import '../models/wish.dart';
import '../models/banner_type.dart';
import '../models/import_result.dart';

class WishCursor {
  final DateTime time;
  final String id;

  const WishCursor({required this.time, required this.id});
}

class WishPage {
  final List<Wish> items;
  final WishCursor? nextCursor;
  final int totalCount;

  const WishPage({
    required this.items,
    required this.nextCursor,
    required this.totalCount,
  });
}

abstract interface class WishRepository {
  Future<List<Wish>> getWishes({
    required String accountId,
    BannerType? bannerType,
    int? rarityFilter,
    String? searchQuery,
    int limit = 100,
    int offset = 0,
  });

  Future<WishPage> getWishPage({
    required String accountId,
    BannerType? bannerType,
    int? rarityFilter,
    String? searchQuery,
    WishCursor? cursor,
    int pageSize = 200,
  });

  Stream<List<Wish>> watchWishes(String accountId);

  Future<int> getWishCount({required String accountId, BannerType? bannerType});

  Future<List<Wish>> getRecentFiveStars({
    required String accountId,
    int limit = 10,
  });

  Future<void> insertWish(Wish wish);

  Future<ImportResult> insertMany(List<Wish> wishes);

  Future<void> updateWish(Wish wish);

  Future<void> deleteWish(String wishId);

  Future<void> deleteMany(List<String> wishIds);

  Future<void> clearAllForAccount(String accountId);

  Future<List<Wish>> getByExternalIds(
    String accountId,
    Iterable<String> externalIds,
  );
}
