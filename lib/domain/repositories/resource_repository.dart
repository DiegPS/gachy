import '../models/resource_state.dart';

abstract interface class ResourceRepository {
  Future<ResourceState> getResources(String accountId);
  Future<void> saveResources(String accountId, ResourceState resources);
  Stream<ResourceState> watchResources(String accountId);
}
