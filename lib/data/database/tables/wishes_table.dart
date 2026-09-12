import 'package:drift/drift.dart';

@DataClassName('WishEntry')
@TableIndex(name: 'wishes_account_idx', columns: {#accountId})
@TableIndex(name: 'wishes_account_time_idx', columns: {#accountId, #time})
@TableIndex(name: 'wishes_account_gacha_idx', columns: {#accountId, #gachaType})
@TableIndex(name: 'wishes_account_rarity_idx', columns: {#accountId, #rarity})
@TableIndex(
  name: 'wishes_account_ext_id_idx',
  columns: {#accountId, #externalWishId},
)
class WishesTable extends Table {
  @override
  String get tableName => 'wishes';

  /// Internal unique ID for the wish record
  TextColumn get id => text()();

  /// Explicit game namespace. Duplicated from the owning account deliberately
  /// so exports and integrity checks never infer a pull's protocol.
  TextColumn get gameId => text().withDefault(const Constant('genshin'))();

  /// Reference to owning account with cascade delete
  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  /// Official HoYoverse unique wish ID (when available from game logs or UIGF)
  TextColumn get externalWishId => text().nullable()();

  /// Timestamp of the pull
  DateTimeColumn get time => dateTime()();

  /// In-game item name (e.g. 'Mona', 'Favonius Sword')
  TextColumn get itemName => text()();

  /// Official item ID if provided in import
  TextColumn get itemId => text().nullable()();

  /// 'character' or 'weapon'
  TextColumn get itemType => text()();

  /// Star rarity (3, 4, 5)
  IntColumn get rarity => integer()();

  /// Official gachaType code ('301', '400', '302', '200', '100')
  TextColumn get gachaType => text()();

  /// Standardized banner category ('character_event', 'weapon_event', 'standard', 'beginner')
  TextColumn get bannerType => text()();

  TextColumn get bannerId => text().nullable()();

  TextColumn get bannerName => text().nullable()();

  /// Source of the record ('automatic', 'uigf', 'paimon_backup', 'manual', 'app_backup')
  TextColumn get source => text()();

  /// Optional link to import session
  TextColumn get importSessionId => text().nullable().customConstraint(
    'NULL REFERENCES import_sessions(id) ON DELETE SET NULL',
  )();

  /// Evaluated pull pity at the moment this wish occurred
  IntColumn get pity => integer().withDefault(const Constant(1))();

  /// Result outcome: 'featured', 'off_banner', 'guaranteed', 'unknown', 'not_applicable'
  TextColumn get result => text().withDefault(const Constant('unknown'))();

  /// User-verifiable Capturing Radiance classification. Derived candidates
  /// use 'possible'; explicit answers persist as 'confirmed'/'not_triggered'.
  TextColumn get radianceResolution =>
      text().withDefault(const Constant('not_applicable'))();

  /// For 5★ pulls: name of the previously obtained 5★
  TextColumn get previousFiveStarName => text().nullable()();

  /// Wishes elapsed since previous 5★
  IntColumn get wishesSincePreviousFiveStar => integer().nullable()();

  /// Original source language code captured during import (e.g. 'es', 'en', 'es-es')
  TextColumn get rawLang => text().nullable()();

  /// Database record creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {accountId, externalWishId},
  ];
}
