import 'package:drift/drift.dart';

// ignore: unused_import, referenced by the SQL foreign-key constraint for Drift codegen
import 'accounts_table.dart';

@DataClassName('WishSyncCheckpointEntry')
class WishSyncCheckpointsTable extends Table {
  @override
  String get tableName => 'wish_sync_checkpoints';

  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  TextColumn get gachaType => text()();

  /// Newest remote wish observed after the last successful sync.
  TextColumn get anchorWishId => text().nullable()();

  DateTimeColumn get anchorWishTime => dateTime().nullable()();

  /// Oldest record returned when the remote window was last exhausted.
  TextColumn get oldestRemoteWishId => text().nullable()();

  DateTimeColumn get oldestRemoteWishTime => dateTime().nullable()();

  DateTimeColumn get lastSuccessfulSyncAt => dateTime()();

  DateTimeColumn get lastFullScanAt => dateTime().nullable()();

  BoolColumn get remoteWindowExhausted =>
      boolean().withDefault(const Constant(false))();

  IntColumn get knownRemoteCount => integer().withDefault(const Constant(0))();

  TextColumn get manifestDigest => text()();

  IntColumn get incrementalRuns => integer().withDefault(const Constant(0))();

  /// Digest of gaps proven unavailable after the last complete remote scan.
  /// Matching gaps remain visible to the user without forcing a full scan on
  /// every launch; any change invalidates the fast path.
  TextColumn get unresolvedGapDigest => text().nullable()();

  IntColumn get unresolvedGapCount =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {accountId, gachaType};
}
