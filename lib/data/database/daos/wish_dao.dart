import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/wishes_table.dart';

part 'wish_dao.g.dart';

@DriftAccessor(tables: [WishesTable])
class WishDao extends DatabaseAccessor<AppDatabase> with _$WishDaoMixin {
  WishDao(super.db);

  /// Queries wishes with optional filters, pagination, and descending chronological order
  Future<List<WishEntry>> getWishes({
    required String accountId,
    String? bannerType,
    int? rarityFilter,
    String? searchQuery,
    int limit = 100,
    int offset = 0,
    DateTime? beforeTime,
    String? beforeId,
  }) {
    final query = select(wishesTable)
      ..where((t) => t.accountId.equals(accountId));

    if (bannerType != null) {
      if (bannerType == 'character_event') {
        query.where(
          (t) =>
              t.bannerType.equals('character_event') |
              t.gachaType.equals('301') |
              t.gachaType.equals('400'),
        );
      } else {
        query.where((t) => t.bannerType.equals(bannerType));
      }
    }

    if (rarityFilter != null) {
      query.where((t) => t.rarity.equals(rarityFilter));
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final pattern = '%${searchQuery.trim().toLowerCase()}%';
      query.where(
        (t) =>
            t.itemName.lower().like(pattern) |
            t.bannerName.lower().like(pattern),
      );
    }

    if (beforeTime != null && beforeId != null) {
      query.where(
        (t) =>
            t.time.isSmallerThanValue(beforeTime) |
            (t.time.equals(beforeTime) & t.id.isSmallerThanValue(beforeId)),
      );
    }

    query
      ..orderBy([
        (t) => OrderingTerm.desc(t.time),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit, offset: offset);

    return query.get();
  }

  /// Streams all wishes for an account in ascending chronological order (pity-canonical)
  Stream<List<WishEntry>> watchWishes(String accountId) {
    return (select(wishesTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.time),
            (t) => OrderingTerm.asc(t.externalWishId),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  /// Fetches all wishes for an account in ascending chronological order
  Future<List<WishEntry>> getAllWishesAscending(String accountId) {
    return (select(wishesTable)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.time),
            (t) => OrderingTerm.asc(t.externalWishId),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  /// Fetches only the small character-event 5-star chain needed to derive
  /// Capturing Radiance review suggestions for paged reads.
  Future<List<WishEntry>> getCharacterFiveStarsAscending(String accountId) {
    return (select(wishesTable)
          ..where(
            (t) =>
                t.accountId.equals(accountId) &
                t.rarity.equals(5) &
                (t.bannerType.equals('character_event') |
                    t.gachaType.equals('301') |
                    t.gachaType.equals('400')),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.time),
            (t) => OrderingTerm.asc(t.externalWishId),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  /// Counts total wishes matching optional banner filter
  Future<int> getWishCount({
    required String accountId,
    String? bannerType,
    int? rarityFilter,
    String? searchQuery,
  }) async {
    final countExp = wishesTable.id.count();
    final query = selectOnly(wishesTable)
      ..addColumns([countExp])
      ..where(wishesTable.accountId.equals(accountId));

    if (bannerType != null) {
      if (bannerType == 'character_event') {
        query.where(
          wishesTable.bannerType.equals('character_event') |
              wishesTable.gachaType.equals('301') |
              wishesTable.gachaType.equals('400'),
        );
      } else {
        query.where(wishesTable.bannerType.equals(bannerType));
      }
    }

    if (rarityFilter != null) {
      query.where(wishesTable.rarity.equals(rarityFilter));
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final pattern = '%${searchQuery.trim().toLowerCase()}%';
      query.where(
        wishesTable.itemName.lower().like(pattern) |
            wishesTable.bannerName.lower().like(pattern),
      );
    }

    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Fetches recent 5★ pulls for account
  Future<List<WishEntry>> getRecentFiveStars({
    required String accountId,
    int limit = 10,
  }) {
    return (select(wishesTable)
          ..where((t) => t.accountId.equals(accountId) & t.rarity.equals(5))
          ..orderBy([
            (t) => OrderingTerm.desc(t.time),
            (t) => OrderingTerm.desc(t.externalWishId),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  Future<void> insertWish(WishesTableCompanion companion) =>
      into(wishesTable).insert(companion);

  Future<void> insertManyWishes(List<WishesTableCompanion> companions) {
    return batch((b) {
      b.insertAll(wishesTable, companions);
    });
  }

  Future<void> updateWish(WishesTableCompanion companion) =>
      update(wishesTable).replace(companion);

  Future<void> updateManyWishes(List<WishesTableCompanion> companions) {
    return batch((b) {
      for (final c in companions) {
        b.replace(wishesTable, c);
      }
    });
  }

  Future<void> deleteWish(String wishId) =>
      (delete(wishesTable)..where((t) => t.id.equals(wishId))).go();

  Future<void> deleteManyWishes(List<String> wishIds) =>
      (delete(wishesTable)..where((t) => t.id.isIn(wishIds))).go();

  Future<void> clearAllForAccount(String accountId) =>
      (delete(wishesTable)..where((t) => t.accountId.equals(accountId))).go();

  Future<List<WishEntry>> getByExternalIds(
    String accountId,
    Iterable<String> externalIds,
  ) async {
    final idList = externalIds.toList();
    if (idList.isEmpty) return [];

    const chunkSize = 500;
    final results = <WishEntry>[];
    for (var i = 0; i < idList.length; i += chunkSize) {
      final chunk = idList.sublist(
        i,
        i + chunkSize > idList.length ? idList.length : i + chunkSize,
      );
      final batch =
          await (select(wishesTable)..where(
                (t) =>
                    t.accountId.equals(accountId) &
                    t.externalWishId.isIn(chunk),
              ))
              .get();
      results.addAll(batch);
    }
    return results;
  }
}
