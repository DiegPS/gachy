import '../../../domain/models/resource_state.dart';
import '../../../domain/repositories/resource_repository.dart';
import '../../database/app_database.dart';
import '../../database/mappers/database_mappers.dart';

class DriftResourceRepository implements ResourceRepository {
  final AppDatabase _db;

  DriftResourceRepository(this._db);

  @override
  Future<ResourceState> getResources(String accountId) async {
    final entry = await _db.resourceDao.getResources(accountId);
    return entry?.toDomain() ?? const ResourceState();
  }

  @override
  Future<void> saveResources(String accountId, ResourceState resources) async {
    final sanitized = ResourceState(
      primogems: resources.primogems < 0 ? 0 : resources.primogems,
      intertwinedFates: resources.intertwinedFates < 0
          ? 0
          : resources.intertwinedFates,
      acquaintFates: resources.acquaintFates < 0 ? 0 : resources.acquaintFates,
      starglitter: resources.starglitter < 0 ? 0 : resources.starglitter,
      genesisCrystals: resources.genesisCrystals < 0
          ? 0
          : resources.genesisCrystals,
    );
    await _db.resourceDao.saveResources(sanitized.toCompanion(accountId));
  }

  @override
  Stream<ResourceState> watchResources(String accountId) {
    return _db.resourceDao.watchResources(accountId).map((entry) {
      return entry?.toDomain() ?? const ResourceState();
    });
  }
}
