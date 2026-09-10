import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/wish_auth_bindings_table.dart';

part 'wish_auth_binding_dao.g.dart';

@DriftAccessor(tables: [WishAuthBindingsTable])
class WishAuthBindingDao extends DatabaseAccessor<AppDatabase>
    with _$WishAuthBindingDaoMixin {
  WishAuthBindingDao(super.db);

  Future<Set<String>> fingerprintsForUid(String uid) async {
    final rows = await (select(
      wishAuthBindingsTable,
    )..where((row) => row.uid.equals(uid))).get();
    return rows.map((row) => row.authkeyFingerprint).toSet();
  }

  Future<void> remember({
    required String fingerprint,
    required String uid,
    required DateTime validatedAt,
  }) {
    return into(wishAuthBindingsTable).insertOnConflictUpdate(
      WishAuthBindingsTableCompanion.insert(
        authkeyFingerprint: fingerprint,
        uid: uid,
        lastValidatedAt: validatedAt,
      ),
    );
  }
}
