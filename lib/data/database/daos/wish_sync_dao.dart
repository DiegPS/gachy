import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/wish_sync_checkpoints_table.dart';
import '../tables/wish_sync_manifest_table.dart';

part 'wish_sync_dao.g.dart';

@DriftAccessor(tables: [WishSyncCheckpointsTable, WishSyncManifestTable])
class WishSyncDao extends DatabaseAccessor<AppDatabase>
    with _$WishSyncDaoMixin {
  WishSyncDao(super.db);

  Future<WishSyncCheckpointEntry?> getCheckpoint({
    required String accountId,
    required String gachaType,
  }) {
    return (select(wishSyncCheckpointsTable)..where(
          (row) =>
              row.accountId.equals(accountId) & row.gachaType.equals(gachaType),
        ))
        .getSingleOrNull();
  }

  Future<void> upsertCheckpoint(WishSyncCheckpointsTableCompanion checkpoint) {
    return into(wishSyncCheckpointsTable).insertOnConflictUpdate(checkpoint);
  }

  Future<void> upsertManifestEntries(
    List<WishSyncManifestTableCompanion> entries,
  ) async {
    if (entries.isEmpty) return;
    await batch((batch) {
      batch.insertAllOnConflictUpdate(wishSyncManifestTable, entries);
    });
  }

  Future<List<String>> getManifestIds({
    required String accountId,
    required String gachaType,
  }) async {
    final rows =
        await (selectOnly(wishSyncManifestTable)
              ..addColumns([wishSyncManifestTable.externalWishId])
              ..where(
                wishSyncManifestTable.accountId.equals(accountId) &
                    wishSyncManifestTable.gachaType.equals(gachaType),
              )
              ..orderBy([
                OrderingTerm.asc(wishSyncManifestTable.externalWishId),
              ]))
            .get();
    return rows
        .map((row) => row.read(wishSyncManifestTable.externalWishId)!)
        .toList(growable: false);
  }

  Future<List<WishEntry>> getLocalWishEvidence({
    required String accountId,
    required String gachaType,
  }) {
    final typeFilter = gachaType == '301'
        ? db.wishesTable.gachaType.isIn(const ['301', '400'])
        : db.wishesTable.gachaType.equals(gachaType);
    return (select(db.wishesTable)
          ..where(
            (row) =>
                row.accountId.equals(accountId) &
                row.externalWishId.isNotNull() &
                typeFilter,
          )
          ..orderBy([(row) => OrderingTerm.desc(row.time)]))
        .get();
  }

  Future<List<String>> getMissingLocalWishIds({
    required String accountId,
    required String gachaType,
  }) async {
    final rows = await customSelect(
      '''
      SELECT manifest.external_wish_id
      FROM wish_sync_manifest AS manifest
      LEFT JOIN wishes AS wish
        ON wish.account_id = manifest.account_id
       AND wish.external_wish_id = manifest.external_wish_id
      WHERE manifest.account_id = ?
        AND manifest.gacha_type = ?
        AND wish.id IS NULL
      ORDER BY manifest.external_wish_id
      ''',
      variables: [Variable<String>(accountId), Variable<String>(gachaType)],
      readsFrom: {wishSyncManifestTable, db.wishesTable},
    ).get();
    return rows
        .map((row) => row.read<String>('external_wish_id'))
        .toList(growable: false);
  }

  Future<int> countLocalWishesOlderThan({
    required String accountId,
    required DateTime oldestRemoteTime,
  }) async {
    final count = db.wishesTable.id.count();
    final query = selectOnly(db.wishesTable)
      ..addColumns([count])
      ..where(
        db.wishesTable.accountId.equals(accountId) &
            db.wishesTable.time.isSmallerThanValue(oldestRemoteTime),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
