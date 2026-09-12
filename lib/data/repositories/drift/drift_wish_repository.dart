import '../../../domain/games/game_id.dart';
import '../../../domain/models/banner_type.dart';
import '../../../domain/models/import_result.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/repositories/wish_repository.dart';
import '../../../domain/services/pity_calculator.dart';
import '../../../domain/services/radiance_review_policy.dart';
import '../../database/app_database.dart';
import '../../database/mappers/database_mappers.dart';
import '../../reference/server_time_helper.dart';

class DriftWishRepository implements WishRepository {
  final AppDatabase _db;
  static const _pityCalc = PityCalculator();

  DriftWishRepository(this._db);

  /// Enriches raw persisted wishes with the only contextual field that is not
  /// stored: whether a 5-star merits Capturing Radiance confirmation.
  ///
  /// All public read paths pass through this method. This keeps SQLite as the
  /// source of stable truth while preventing Overview, streams, and paginated
  /// Wish History from presenting different versions of the same pull.
  Future<List<Wish>> _withRadianceReviewState(
    String accountId,
    Iterable<Wish> wishes,
  ) async {
    final requested = wishes.toList(growable: false);
    if (requested.isEmpty) return const [];

    if (!requested.any(
      (wish) => wish.radianceResolution == RadianceResolution.possible,
    )) {
      return requested;
    }

    final chainEntries = await _db.wishDao.getCharacterFiveStarsAscending(
      accountId,
    );
    final reviewedChain = RadianceReviewPolicy.apply(
      chainEntries.map((entry) => entry.toDomain()).toList(growable: false),
    );
    final reviewById = {
      for (final wish in reviewedChain) wish.id: wish.radianceReviewSuggested,
    };

    return requested
        .map(
          (wish) => wish.copyWith(
            radianceReviewSuggested: reviewById[wish.id] ?? false,
          ),
        )
        .toList(growable: false);
  }

  Future<Map<String, Wish>> _getCalculatedMap(String accountId) async {
    final account = await _db.accountDao.getAccountById(accountId);
    final region = ServerRegion.resolve(
      accountServer: account?.server,
      uid: account?.uid,
      gameId: account == null
          ? GameId.genshinImpact
          : GameId.fromStorage(account.gameId),
    );

    final allEntries = await _db.wishDao.getAllWishesAscending(accountId);
    final domainWishes = allEntries.map((e) => e.toDomain()).toList();

    final map = <String, Wish>{};
    final toUpdate = <WishesTableCompanion>[];
    final existingById = {for (final e in allEntries) e.id: e};

    for (final b in BannerType.values) {
      final res = _pityCalc.calculatePityChain(
        wishesChronologicalAscending: domainWishes,
        bannerType: b,
        region: region,
        server: account?.server,
        uid: account?.uid,
      );
      for (final w in res.wishesWithCalculatedPity) {
        map[w.id] = w;
        final oldEntry = existingById[w.id];
        if (oldEntry != null) {
          final oldResultStr = oldEntry.result;
          final newResultStr = DbEnumCodec.wishResultToString(w.result);
          if (oldEntry.pity != w.pity ||
              oldResultStr != newResultStr ||
              oldEntry.radianceResolution !=
                  DbEnumCodec.radianceResolutionToString(
                    w.radianceResolution,
                  ) ||
              oldEntry.previousFiveStarName != w.previousFiveStarName ||
              oldEntry.wishesSincePreviousFiveStar !=
                  w.wishesSincePreviousFiveStar) {
            toUpdate.add(w.toCompanion());
          }
        }
      }
    }

    if (toUpdate.isNotEmpty) {
      await _db.wishDao.updateManyWishes(toUpdate);
    }

    return map;
  }

  /// Reattaches the complete, derived outcome model to rows selected by a
  /// paginated or filtered query.
  ///
  /// SQLite intentionally keeps the compact legacy [WishResult], which cannot
  /// represent "featured item, but prior guarantee unknown". Every read path
  /// must therefore use the chronological chain calculated from the raw wish
  /// history before exposing a [Wish] to the UI.
  Future<List<Wish>> _withCalculatedState(
    String accountId,
    Iterable<WishEntry> entries,
  ) async {
    final requested = entries.toList(growable: false);
    if (requested.isEmpty) return const [];

    final calculatedById = await _getCalculatedMap(accountId);
    final calculated = requested
        .map((entry) {
          final wish = calculatedById[entry.id];
          if (wish == null) {
            throw StateError(
              'Wish ${entry.id} was omitted from the canonical pity projection',
            );
          }
          return wish;
        })
        .toList(growable: false);
    return _withRadianceReviewState(accountId, calculated);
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
    final bannerCode = bannerType != null
        ? DbEnumCodec.bannerTypeToString(bannerType)
        : null;

    final entries = await _db.wishDao.getWishes(
      accountId: accountId,
      bannerType: bannerCode,
      rarityFilter: rarityFilter,
      searchQuery: searchQuery,
      limit: limit,
      offset: offset,
    );

    return _withCalculatedState(accountId, entries);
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
    final bannerCode = bannerType == null
        ? null
        : DbEnumCodec.bannerTypeToString(bannerType);
    final entries = await _db.wishDao.getWishes(
      accountId: accountId,
      bannerType: bannerCode,
      rarityFilter: rarityFilter,
      searchQuery: searchQuery,
      limit: pageSize + 1,
      beforeTime: cursor?.time,
      beforeId: cursor?.id,
    );
    final hasMore = entries.length > pageSize;
    final visible = hasMore ? entries.take(pageSize).toList() : entries;
    final total = await _db.wishDao.getWishCount(
      accountId: accountId,
      bannerType: bannerCode,
      rarityFilter: rarityFilter,
      searchQuery: searchQuery,
    );
    final last = visible.lastOrNull;
    final enriched = await _withCalculatedState(accountId, visible);
    return WishPage(
      items: enriched,
      nextCursor: hasMore && last != null
          ? WishCursor(time: last.time, id: last.id)
          : null,
      totalCount: total,
    );
  }

  @override
  Stream<List<Wish>> watchWishes(String accountId) {
    return _db.wishDao
        .watchWishes(accountId)
        .asyncMap((entries) => _withCalculatedState(accountId, entries));
  }

  @override
  Future<int> getWishCount({
    required String accountId,
    BannerType? bannerType,
  }) async {
    final bannerCode = bannerType != null
        ? DbEnumCodec.bannerTypeToString(bannerType)
        : null;

    return _db.wishDao.getWishCount(
      accountId: accountId,
      bannerType: bannerCode,
    );
  }

  @override
  Future<List<Wish>> getRecentFiveStars({
    required String accountId,
    int limit = 10,
  }) async {
    final entries = await _db.wishDao.getRecentFiveStars(
      accountId: accountId,
      limit: limit,
    );
    return _withCalculatedState(accountId, entries);
  }

  Future<void> recalculateAllPity(String accountId) async {
    for (final b in BannerType.values) {
      await _recalculatePityForBanner(accountId, b);
    }
  }

  Future<void> _recalculatePityForBanner(
    String accountId,
    BannerType bannerType,
  ) async {
    final account = await _db.accountDao.getAccountById(accountId);
    final region = ServerRegion.resolve(
      accountServer: account?.server,
      uid: account?.uid,
      gameId: account == null
          ? GameId.genshinImpact
          : GameId.fromStorage(account.gameId),
    );

    final allEntries = await _db.wishDao.getAllWishesAscending(accountId);
    final domainWishes = allEntries.map((e) => e.toDomain()).toList();

    final result = _pityCalc.calculatePityChain(
      wishesChronologicalAscending: domainWishes,
      bannerType: bannerType,
      region: region,
      server: account?.server,
      uid: account?.uid,
    );

    final existingById = {for (final w in domainWishes) w.id: w};

    final toUpdate = <WishesTableCompanion>[];
    for (final updated in result.wishesWithCalculatedPity) {
      final old = existingById[updated.id];
      if (old == null ||
          old.pity != updated.pity ||
          old.result != updated.result ||
          old.radianceResolution != updated.radianceResolution ||
          old.previousFiveStarName != updated.previousFiveStarName ||
          old.wishesSincePreviousFiveStar !=
              updated.wishesSincePreviousFiveStar) {
        toUpdate.add(updated.toCompanion());
      }
    }

    if (toUpdate.isNotEmpty) {
      await _db.wishDao.updateManyWishes(toUpdate);
    }
  }

  @override
  Future<void> insertWish(Wish wish) async {
    await _db.transaction(() async {
      await _validateGameOwnership([wish]);
      await _db.wishDao.insertWish(wish.toCompanion());
      await _recalculatePityForBanner(wish.accountId, wish.bannerType);
    });
  }

  @override
  Future<ImportResult> insertMany(List<Wish> wishes) async {
    if (wishes.isEmpty) {
      return const ImportResult();
    }

    int insertedCount = 0;
    int duplicateCount = 0;
    int conflictCount = 0;
    final conflictList = <WishConflict>[];

    await _db.transaction(() async {
      await _validateGameOwnership(wishes);
      // Group by account to ensure strict multi-account isolation during bulk insert
      final accountIds = wishes.map((w) => w.accountId).toSet();
      final existingMap = <(String, String), Wish>{};

      for (final accId in accountIds) {
        final accExternalIds = wishes
            .where((w) => w.accountId == accId)
            .map((w) => w.externalWishId)
            .whereType<String>()
            .toSet();
        if (accExternalIds.isNotEmpty) {
          final existingEntries = await _db.wishDao.getByExternalIds(
            accId,
            accExternalIds,
          );
          for (final e in existingEntries) {
            if (e.externalWishId != null) {
              existingMap[(e.accountId, e.externalWishId!)] = e.toDomain();
            }
          }
        }
      }

      final toInsert = <WishesTableCompanion>[];

      for (final wish in wishes) {
        if (wish.externalWishId != null &&
            existingMap.containsKey((wish.accountId, wish.externalWishId!))) {
          final existing = existingMap[(wish.accountId, wish.externalWishId!)]!;
          final itemIdsConflict =
              existing.itemId != null &&
              wish.itemId != null &&
              existing.itemId != wish.itemId;
          if (existing.rarity == wish.rarity && !itemIdsConflict) {
            // HoYoverse localizes item names and item-type labels according to
            // the request language. The same immutable official wish ID may
            // therefore arrive as "The Flute" and "Flauta" across imports.
            // That is a duplicate, not data corruption.
            duplicateCount++;
          } else {
            conflictCount++;
            conflictList.add(
              WishConflict(
                externalWishId: wish.externalWishId!,
                existingWish: existing,
                incomingWish: wish,
                reason: 'Mismatched rarity or canonical item ID for the same official wish ID',
              ),
            );
          }
        } else {
          toInsert.add(wish.toCompanion());
          if (wish.externalWishId != null) {
            existingMap[(wish.accountId, wish.externalWishId!)] = wish;
          }
          insertedCount++;
        }
      }

      if (toInsert.isNotEmpty) {
        await _db.wishDao.insertManyWishes(toInsert);

        final affectedBanners = wishes
            .map((w) => (w.accountId, w.bannerType))
            .toSet();

        for (final (accId, banner) in affectedBanners) {
          await _recalculatePityForBanner(accId, banner);
        }
      }
    });

    return ImportResult(
      detected: wishes.length,
      inserted: insertedCount,
      duplicates: duplicateCount,
      conflicts: conflictCount,
      conflictDetails: conflictList,
    );
  }

  @override
  Future<void> updateWish(Wish wish) async {
    await _db.transaction(() async {
      await _validateGameOwnership([wish]);
      await _db.wishDao.updateWish(wish.toCompanion());
      await _recalculatePityForBanner(wish.accountId, wish.bannerType);
    });
  }

  Future<void> _validateGameOwnership(Iterable<Wish> wishes) async {
    final expectedByAccount = <String, GameId>{};
    for (final wish in wishes) {
      final prior = expectedByAccount[wish.accountId];
      if (prior != null && prior != wish.gameId) {
        throw StateError(
          'One account cannot receive pull records from multiple games.',
        );
      }
      expectedByAccount[wish.accountId] = wish.gameId;
    }
    for (final entry in expectedByAccount.entries) {
      final account = await _db.accountDao.getAccountById(entry.key);
      if (account == null) {
        throw StateError('Cannot save pulls for a missing account.');
      }
      if (GameId.fromStorage(account.gameId) != entry.value) {
        throw StateError(
          'Pull game ${entry.value.storageKey} does not match account ${entry.key}.',
        );
      }
    }
  }

  @override
  Future<void> deleteWish(String wishId) async {
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.wishesTable,
      )..where((t) => t.id.equals(wishId))).getSingleOrNull();

      await _db.wishDao.deleteWish(wishId);

      if (existing != null) {
        final domainWish = existing.toDomain();
        await _recalculatePityForBanner(
          domainWish.accountId,
          domainWish.bannerType,
        );
      }
    });
  }

  @override
  Future<void> deleteMany(List<String> wishIds) async {
    if (wishIds.isEmpty) return;

    await _db.transaction(() async {
      final existingList = await (_db.select(
        _db.wishesTable,
      )..where((t) => t.id.isIn(wishIds))).get();

      await _db.wishDao.deleteManyWishes(wishIds);

      final affected = existingList
          .map(
            (e) =>
                (e.accountId, DbEnumCodec.bannerTypeFromString(e.bannerType)),
          )
          .toSet();

      for (final (accId, banner) in affected) {
        await _recalculatePityForBanner(accId, banner);
      }
    });
  }

  @override
  Future<void> clearAllForAccount(String accountId) async {
    await _db.wishDao.clearAllForAccount(accountId);
  }

  @override
  Future<List<Wish>> getByExternalIds(
    String accountId,
    Iterable<String> externalIds,
  ) async {
    final entries = await _db.wishDao.getByExternalIds(accountId, externalIds);
    return entries.map((e) => e.toDomain()).toList();
  }
}
