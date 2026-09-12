import 'package:drift/drift.dart';

@DataClassName('PlannerTargetEntry')
@TableIndex(name: 'planner_account_idx', columns: {#accountId})
@TableIndex(
  name: 'planner_account_order_idx',
  columns: {#accountId, #orderIndex},
)
class PlannerTargetsTable extends Table {
  @override
  String get tableName => 'planner_targets';

  TextColumn get id => text()();

  TextColumn get accountId => text().customConstraint(
    'NOT NULL REFERENCES accounts(id) ON DELETE CASCADE',
  )();

  TextColumn get name => text()();
  TextColumn get canonicalItemId => text().nullable()();
  TextColumn get bannerInstanceId => text().nullable()();

  /// 'character' or 'weapon'
  TextColumn get itemType => text()();

  /// 'C0', 'C1', 'C2', 'R1', 'R2', etc.
  TextColumn get desiredState => text()();

  /// 'hard_lock', 'optional', 'one_shot'
  TextColumn get priority => text()();

  DateTimeColumn get estimatedDate => dateTime()();

  IntColumn get orderIndex => integer().withDefault(const Constant(0))();

  TextColumn get note => text().withDefault(const Constant(''))();

  /// Canonical ownership copy counts:
  /// Characters: 0 = unowned, 1 = C0, 2 = C1, ..., 7 = C6
  /// Weapons: 0 = unowned, 1 = R1, 2 = R2, ..., 5 = R5
  IntColumn get currentCopies => integer().withDefault(const Constant(0))();

  IntColumn get desiredCopies => integer().withDefault(const Constant(1))();

  DateTimeColumn get availableFrom => dateTime().nullable()();

  DateTimeColumn get deadline => dateTime().nullable()();

  TextColumn get dateSource =>
      text().withDefault(const Constant('estimated'))();

  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
