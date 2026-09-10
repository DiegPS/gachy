import 'package:drift/drift.dart';

@DataClassName('AccountEntry')
class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  /// Stable internal identifier (primary key)
  TextColumn get id => text()();

  /// Official HoYoverse UID if known (nullable until linked/imported)
  TextColumn get uid => text().nullable()();

  /// Server region code (e.g. 'america', 'europe', 'asia', 'tw_hk_mo')
  TextColumn get server => text().withDefault(const Constant('america'))();

  /// In-game Traveler nickname if provided
  TextColumn get nickname => text().nullable()();

  /// User-defined label / profile alias
  TextColumn get customLabel =>
      text().withDefault(const Constant('Traveler'))();

  /// Account profile creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Timestamp of when the account was last actively selected
  DateTimeColumn get lastUsedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
