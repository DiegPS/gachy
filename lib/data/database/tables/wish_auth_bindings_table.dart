import 'package:drift/drift.dart';

/// One-way fingerprints of validated authkeys. Credentials are never stored.
@DataClassName('WishAuthBindingEntry')
class WishAuthBindingsTable extends Table {
  @override
  String get tableName => 'wish_auth_bindings';

  TextColumn get gameId => text().withDefault(const Constant('genshin'))();
  TextColumn get authkeyFingerprint => text()();
  TextColumn get uid => text()();
  DateTimeColumn get lastValidatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {gameId, authkeyFingerprint};
}
