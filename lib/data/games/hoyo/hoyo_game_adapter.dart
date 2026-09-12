import '../../../domain/games/game_descriptor.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../../domain/services/game_adapter.dart';
import '../../../domain/services/local_game_bridge.dart';

class HoyoGameAdapter implements GameAdapter {
  HoyoGameAdapter({
    required HoyoGameProfile profile,
    required this.localGameBridge,
  }) : descriptor = _descriptorFor(profile);

  @override
  final LocalGameBridge localGameBridge;

  @override
  final GameDescriptor descriptor;

  static GameDescriptor _descriptorFor(HoyoGameProfile profile) {
    final isHsr = profile.gameId == GameId.honkaiStarRail;
    return GameDescriptor(
      id: profile.gameId,
      displayName: profile.displayName,
      vocabulary: GameVocabulary(
        pullSingular: isHsr ? 'Warp' : 'Signal Search',
        pullPlural: isHsr ? 'Warps' : 'Signal Searches',
        historyLabel: profile.historyName,
        poolLabel: isHsr ? 'Warp' : 'Channel',
      ),
      capabilities: const GameCapabilitySet(
        localImport: true,
        automaticSync: true,
        manualEntry: true,
        planner: false,
        resources: false,
      ),
      pools: [
        for (final code in profile.bannerCodes)
          GamePoolDefinition(
            code: code,
            kind: profile.bannerTypeFor(code).name,
            hardPity: profile.bannerTypeFor(code).hardPity,
            softPity: profile.bannerTypeFor(code).softPity,
          ),
      ],
      resources: isHsr
          ? const [
              GameResourceDefinition(
                id: 'stellar_jade',
                displayName: 'Stellar Jade',
                unitsPerPull: 160,
              ),
              GameResourceDefinition(
                id: 'star_rail_special_pass',
                displayName: 'Star Rail Special Pass',
              ),
              GameResourceDefinition(
                id: 'star_rail_pass',
                displayName: 'Star Rail Pass',
              ),
            ]
          : const [
              GameResourceDefinition(
                id: 'polychrome',
                displayName: 'Polychrome',
                unitsPerPull: 160,
              ),
              GameResourceDefinition(
                id: 'encrypted_master_tape',
                displayName: 'Encrypted Master Tape',
              ),
              GameResourceDefinition(
                id: 'master_tape',
                displayName: 'Master Tape',
              ),
            ],
      transferFormats: const {'uigf_4_2', 'gachy_backup'},
    );
  }
}
