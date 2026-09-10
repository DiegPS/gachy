import 'dart:async';

import '../../../domain/models/wish.dart';
import '../../../domain/models/banner_type.dart';
import '../../../domain/models/import_result.dart';
import '../../../domain/repositories/wish_repository.dart';
import '../../../domain/services/pity_calculator.dart';
import '../../mock_data.dart';

class MockWishRepository implements WishRepository {
  late final List<Wish> _wishes;
  final _wishControllers = <String, StreamController<List<Wish>>>{};

  StreamController<List<Wish>> _getController(String accountId) {
    return _wishControllers.putIfAbsent(
      accountId,
      () => StreamController<List<Wish>>.broadcast(),
    );
  }

  void _notify(String accountId) {
    final list = _wishes.where((w) => w.accountId == accountId).toList();
    list.sort((a, b) => a.time.compareTo(b.time));
    _getController(accountId).add(list);
  }

  @override
  Stream<List<Wish>> watchWishes(String accountId) async* {
    final list = _wishes.where((w) => w.accountId == accountId).toList();
    list.sort((a, b) => a.time.compareTo(b.time));
    yield list;
    yield* _getController(accountId).stream;
  }

  MockWishRepository() {
    _wishes = MockData.generateMockWishes();
  }

  List<Wish> getWishesSync(String accountId) {
    final list = _wishes.where((w) => w.accountId == accountId).toList();
    list.sort((a, b) => a.time.compareTo(b.time));
    return list;
  }

  @override
  Future<List<Wish>> getWishes({
    required String accountId,
    BannerType? bannerType,
    int? rarityFilter,
    String? searchQuery,
    int limit = 100,
    int offset = 0,
  }) async {
    var filtered = _wishes.where((w) => w.accountId == accountId);

    if (bannerType != null) {
      filtered = filtered.where((w) => w.bannerType == bannerType);
    }

    if (rarityFilter != null) {
      filtered = filtered.where((w) => w.rarity == rarityFilter);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final query = searchQuery.trim().toLowerCase();
      filtered = filtered.where(
        (w) =>
            w.itemName.toLowerCase().contains(query) ||
            (w.bannerName?.toLowerCase().contains(query) ?? false),
      );
    }

    final list = filtered.toList();
    // Sort descending by time
    list.sort((a, b) => b.time.compareTo(a.time));

    final end = (offset + limit < list.length) ? offset + limit : list.length;
    if (offset >= list.length) return [];
    return list.sublist(offset, end);
  }

  @override
  Future<WishPage> getWishPage({
    required String accountId,
    BannerType? bannerType,
    int? rarityFilter,
    String? searchQuery,
    WishCursor? cursor,
    int pageSize = 200,
  }) async {
    final all = await getWishes(
      accountId: accountId,
      bannerType: bannerType,
      rarityFilter: rarityFilter,
      searchQuery: searchQuery,
      limit: 100000,
    );
    var start = 0;
    if (cursor != null) {
      final index = all.indexWhere(
        (wish) => wish.time == cursor.time && wish.id == cursor.id,
      );
      start = index < 0 ? all.length : index + 1;
    }
    final end = (start + pageSize).clamp(0, all.length);
    final items = all.sublist(start, end);
    final last = items.lastOrNull;
    return WishPage(
      items: items,
      nextCursor: end < all.length && last != null
          ? WishCursor(time: last.time, id: last.id)
          : null,
      totalCount: all.length,
    );
  }

  @override
  Future<int> getWishCount({
    required String accountId,
    BannerType? bannerType,
  }) async {
    var filtered = _wishes.where((w) => w.accountId == accountId);
    if (bannerType != null) {
      filtered = filtered.where((w) => w.bannerType == bannerType);
    }
    return filtered.length;
  }

  @override
  Future<List<Wish>> getRecentFiveStars({
    required String accountId,
    int limit = 10,
  }) async {
    final fiveStars = _wishes
        .where((w) => w.accountId == accountId && w.rarity == 5)
        .toList();
    fiveStars.sort((a, b) => b.time.compareTo(a.time));
    return fiveStars.take(limit).toList();
  }

  void _recalculatePityForBanner(String accountId, BannerType bannerType) {
    final bannerWishes =
        _wishes
            .where(
              (w) =>
                  w.accountId == accountId &&
                  (bannerType == BannerType.characterEvent
                      ? (w.bannerType == BannerType.characterEvent ||
                            w.gachaType == '301' ||
                            w.gachaType == '400')
                      : w.bannerType == bannerType),
            )
            .toList()
          ..sort((a, b) => a.time.compareTo(b.time));

    const pityCalc = PityCalculator();
    final result = pityCalc.calculatePityChain(
      wishesChronologicalAscending: bannerWishes,
      bannerType: bannerType,
    );

    for (final updated in result.wishesWithCalculatedPity) {
      final idx = _wishes.indexWhere((w) => w.id == updated.id);
      if (idx != -1) {
        _wishes[idx] = updated;
      }
    }
  }

  @override
  Future<void> insertWish(Wish wish) async {
    _wishes.add(wish);
    _recalculatePityForBanner(wish.accountId, wish.bannerType);
    _notify(wish.accountId);
  }

  @override
  Future<ImportResult> insertMany(List<Wish> wishes) async {
    int inserted = 0;
    int duplicates = 0;
    int conflicts = 0;
    final conflictList = <WishConflict>[];

    for (final wish in wishes) {
      if (wish.externalWishId != null) {
        final existingIdx = _wishes.indexWhere(
          (w) =>
              w.accountId == wish.accountId &&
              w.externalWishId == wish.externalWishId,
        );
        if (existingIdx != -1) {
          final existing = _wishes[existingIdx];
          if (existing.itemName == wish.itemName &&
              existing.rarity == wish.rarity) {
            duplicates++;
          } else {
            conflicts++;
            conflictList.add(
              WishConflict(
                externalWishId: wish.externalWishId!,
                existingWish: existing,
                incomingWish: wish,
                reason: 'Item mismatch for same external wish ID',
              ),
            );
          }
          continue;
        }
      }
      _wishes.add(wish);
      inserted++;
    }

    final banners = wishes.map((w) => (w.accountId, w.bannerType)).toSet();
    for (final (accId, banner) in banners) {
      _recalculatePityForBanner(accId, banner);
    }
    final accounts = wishes.map((w) => w.accountId).toSet();
    for (final accId in accounts) {
      _notify(accId);
    }

    return ImportResult(
      detected: wishes.length,
      inserted: inserted,
      duplicates: duplicates,
      conflicts: conflicts,
      conflictDetails: conflictList,
    );
  }

  @override
  Future<void> updateWish(Wish wish) async {
    final idx = _wishes.indexWhere((w) => w.id == wish.id);
    if (idx != -1) {
      _wishes[idx] = wish;
      _recalculatePityForBanner(wish.accountId, wish.bannerType);
      _notify(wish.accountId);
    }
  }

  @override
  Future<void> deleteWish(String wishId) async {
    final idx = _wishes.indexWhere((w) => w.id == wishId);
    if (idx != -1) {
      final target = _wishes[idx];
      _wishes.removeAt(idx);
      _recalculatePityForBanner(target.accountId, target.bannerType);
      _notify(target.accountId);
    }
  }

  @override
  Future<void> deleteMany(List<String> wishIds) async {
    final idSet = wishIds.toSet();
    final affected = _wishes.where((w) => idSet.contains(w.id)).toList();
    _wishes.removeWhere((w) => idSet.contains(w.id));
    final banners = affected.map((w) => (w.accountId, w.bannerType)).toSet();
    for (final (accId, banner) in banners) {
      _recalculatePityForBanner(accId, banner);
    }
    final accounts = affected.map((w) => w.accountId).toSet();
    for (final accId in accounts) {
      _notify(accId);
    }
  }

  @override
  Future<void> clearAllForAccount(String accountId) async {
    _wishes.removeWhere((w) => w.accountId == accountId);
    _notify(accountId);
  }

  @override
  Future<List<Wish>> getByExternalIds(
    String accountId,
    Iterable<String> externalIds,
  ) async {
    final idSet = externalIds.toSet();
    return _wishes
        .where(
          (w) =>
              w.accountId == accountId &&
              w.externalWishId != null &&
              idSet.contains(w.externalWishId),
        )
        .toList();
  }
}
