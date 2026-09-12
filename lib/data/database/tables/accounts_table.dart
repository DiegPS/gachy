import 'package:drift/drift.dart';

@DataClassName('AccountEntry')
class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  /// Stable internal identifier (primary key)
  TextColumn get id => text()();

  /// Stable game namespace. New games add adapters, never account columns.
  TextColumn get gameId => text().withDefault(const Constant('genshin'))();

  /// Official HoYoverse UID discovered from an authenticated Wish History.
  /// A UID is unique only inside a game namespace.
  TextColumn get uid => text()();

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

  @override
  List<Set<Column>> get uniqueKeys => [
    {gameId, uid},
  ];
}
