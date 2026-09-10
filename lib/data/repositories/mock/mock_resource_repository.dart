import 'dart:async';

import '../../../domain/models/resource_state.dart';
import '../../../domain/repositories/resource_repository.dart';
import '../../mock_data.dart';

class MockResourceRepository implements ResourceRepository {
  final Map<String, ResourceState> _accountResources = {
    'acc_america_main': MockData.initialResources,
    'acc_europe_alt': const ResourceState(
      primogems: 3200,
      intertwinedFates: 5,
      acquaintFates: 2,
      starglitter: 10,
      genesisCrystals: 0,
    ),
  };

  final _resourceControllers = <String, StreamController<ResourceState>>{};

  StreamController<ResourceState> _getController(String accountId) {
    return _resourceControllers.putIfAbsent(
      accountId,
      () => StreamController<ResourceState>.broadcast(),
    );
  }

  @override
  Future<ResourceState> getResources(String accountId) async {
    return _accountResources[accountId] ?? const ResourceState();
  }

  ResourceState getResourcesSync(String accountId) {
    return _accountResources[accountId] ?? const ResourceState();
  }

  @override
  Future<void> saveResources(String accountId, ResourceState resources) async {
    _accountResources[accountId] = resources;
    _getController(accountId).add(resources);
  }

  @override
  Stream<ResourceState> watchResources(String accountId) async* {
    yield await getResources(accountId);
    yield* _getController(accountId).stream;
  }
}
