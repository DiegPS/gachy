import '../../../domain/games/game_descriptor.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../../domain/services/game_adapter.dart';
import '../../../domain/services/local_game_bridge.dart';

class GenshinGameAdapter implements GameAdapter {
  const GenshinGameAdapter({required this.localGameBridge});

  @override
  final LocalGameBridge localGameBridge;

  @override
  GameDescriptor get descriptor => _descriptor;

  static final GameDescriptor _descriptor = GameDescriptor(
    id: GameId.genshinImpact,
    displayName: 'Genshin Impact',
    vocabulary: const GameVocabulary(
      pullSingular: 'Wish',
      pullPlural: 'Wishes',
      historyLabel: 'Wish History',
      poolLabel: 'Banner',
    ),
    capabilities: const GameCapabilitySet(
      localImport: true,
      automaticSync: true,
      manualEntry: true,
      planner: true,
      resources: true,
    ),
    pools: [
      for (final banner in HoyoGameProfile.genshin.visibleBannerTypes)
        GamePoolDefinition(
          code: banner.gachaTypeCode,
          kind: banner.name,
          hardPity: banner.hardPity,
          softPity: banner.softPity,
        ),
    ],
    resources: const [
      GameResourceDefinition(
        id: 'primogems',
        displayName: 'Primogems',
        unitsPerPull: 160,
      ),
      GameResourceDefinition(
        id: 'intertwined_fates',
        displayName: 'Intertwined Fates',
      ),
      GameResourceDefinition(
        id: 'acquaint_fates',
        displayName: 'Acquaint Fates',
      ),
      GameResourceDefinition(id: 'starglitter', displayName: 'Starglitter'),
      GameResourceDefinition(
        id: 'genesis_crystals',
        displayName: 'Genesis Crystals',
      ),
    ],
    transferFormats: const {'uigf_4_2', 'gachy_backup'},
  );
}
