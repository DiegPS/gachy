import 'package:drift/drift.dart';

// ignore: unused_import, referenced by the SQL foreign-key constraint for Drift codegen
import 'accounts_table.dart';

@DataClassName('WishSyncManifestEntry')
@TableIndex(
  name: 'wish_sync_manifest_account_banner_idx',
  columns: {#accountId, #gachaType},
)
class WishSyncManifestTable extends Table {
  @override
  String get tableName => 'wish_sync_manifest';

  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  TextColumn get gachaType => text()();

  TextColumn get externalWishId => text()();

  DateTimeColumn get wishTime => dateTime()();

  DateTimeColumn get firstObservedAt => dateTime()();

  DateTimeColumn get lastObservedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {accountId, gachaType, externalWishId};
}
