import '../games/game_descriptor.dart';
import '../games/game_id.dart';
import 'local_game_bridge.dart';

abstract interface class GameAdapter {
  GameDescriptor get descriptor;
  LocalGameBridge get localGameBridge;
}

class GameAdapterRegistry {
  GameAdapterRegistry(Iterable<GameAdapter> adapters)
    : _adapters = Map.unmodifiable({
        for (final adapter in adapters) adapter.descriptor.id: adapter,
      }) {
    if (_adapters.length != adapters.length) {
      throw ArgumentError('Only one adapter may be registered per game.');
    }
  }

  final Map<GameId, GameAdapter> _adapters;

  List<GameDescriptor> get supportedGames =>
      List.unmodifiable(_adapters.values.map((adapter) => adapter.descriptor));

  bool supports(GameId gameId) => _adapters.containsKey(gameId);

  GameAdapter require(GameId gameId) {
    final adapter = _adapters[gameId];
    if (adapter == null) {
      throw UnsupportedError('No adapter registered for ${gameId.storageKey}.');
    }
    return adapter;
  }
}
