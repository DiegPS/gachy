import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_provider.dart';
import '../../../data/games/genshin/genshin_game_adapter.dart';
import '../../../data/games/hoyo/hoyo_game_adapter.dart';
import '../../../data/importers/genshin/local_game_bridge_impl.dart';
import '../../../data/repositories/drift/drift_backup_repository.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../../domain/services/game_adapter.dart';
import '../../accounts/providers/account_provider.dart';
import '../../wishes/providers/wish_history_provider.dart';

final gameAdapterRegistryProvider = Provider<GameAdapterRegistry>((ref) {
  final database = ref.watch(appDatabaseProvider);
  if (database == null) {
    throw StateError('Database must be initialized before game adapters.');
  }

  final genshinBridge = LocalGameBridgeImpl(
    accountRepository: ref.watch(accountRepositoryProvider),
    wishRepository: ref.watch(wishRepositoryProvider),
    database: database,
    backupRepository: DriftBackupRepository(database),
  );
  LocalGameBridgeImpl bridgeFor(HoyoGameProfile profile) => LocalGameBridgeImpl(
    accountRepository: ref.watch(accountRepositoryProvider),
    wishRepository: ref.watch(wishRepositoryProvider),
    database: database,
    backupRepository: DriftBackupRepository(database),
    profile: profile,
  );
  return GameAdapterRegistry([
    GenshinGameAdapter(localGameBridge: genshinBridge),
    HoyoGameAdapter(
      profile: HoyoGameProfile.starRail,
      localGameBridge: bridgeFor(HoyoGameProfile.starRail),
    ),
    HoyoGameAdapter(
      profile: HoyoGameProfile.zenless,
      localGameBridge: bridgeFor(HoyoGameProfile.zenless),
    ),
  ]);
});

class ActiveGameIdNotifier extends Notifier<GameId> {
  @override
  GameId build() {
    final account = ref.watch(activeAccountProvider);
    return account?.gameId ?? GameId.genshinImpact;
  }

  void select(GameId gameId) {
    state = gameId;
  }
}

final activeGameIdProvider = NotifierProvider<ActiveGameIdNotifier, GameId>(
  ActiveGameIdNotifier.new,
);

final activeGameAdapterProvider = Provider<GameAdapter>((ref) {
  final registry = ref.watch(gameAdapterRegistryProvider);
  return registry.require(ref.watch(activeGameIdProvider));
});
