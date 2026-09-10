import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/resources_table.dart';

part 'resource_dao.g.dart';

@DriftAccessor(tables: [ResourcesTable])
class ResourceDao extends DatabaseAccessor<AppDatabase>
    with _$ResourceDaoMixin {
  ResourceDao(super.db);

  Future<ResourceEntry?> getResources(String accountId) => (select(
    resourcesTable,
  )..where((t) => t.accountId.equals(accountId))).getSingleOrNull();

  Stream<ResourceEntry?> watchResources(String accountId) => (select(
    resourcesTable,
  )..where((t) => t.accountId.equals(accountId))).watchSingleOrNull();

  Future<void> saveResources(ResourcesTableCompanion companion) =>
      into(resourcesTable).insertOnConflictUpdate(companion);
}
