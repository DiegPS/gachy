import '../models/banner_type.dart';
import 'game_id.dart';

/// Immutable protocol and Windows-client metadata for one HoYoverse game.
///
/// Keeping these values outside the importer prevents game detection, endpoint
/// validation and pity pools from silently falling back to Genshin rules.
class HoyoGameProfile {
  const HoyoGameProfile({
    required this.gameId,
    required this.displayName,
    required this.historyName,
    required this.processNames,
    required this.localLowPaths,
    required this.logFileNames,
    required this.logPathPrefix,
    this.logPathSuffix = '',
    required this.allowedApiHosts,
    required this.allowedApiMethods,
    required this.defaultGameBiz,
    required this.bannerCodes,
    required this.bannerTypes,
    required this.bannerNames,
    this.poolParameter = 'gacha_type',
    this.poolApiMethods = const {},
  });

  final GameId gameId;
  final String displayName;
  final String historyName;
  final List<String> processNames;
  final List<List<String>> localLowPaths;
  final List<String> logFileNames;
  final String logPathPrefix;
  final String logPathSuffix;
  final Set<String> allowedApiHosts;
  final Set<String> allowedApiMethods;
  final String defaultGameBiz;
  final List<String> bannerCodes;
  final Map<String, BannerType> bannerTypes;
  final Map<String, String> bannerNames;

  /// Query parameter that selects the pool. Zenless Zone Zero filters by
  /// `real_gacha_type`; its `gacha_type` does not select a channel.
  final String poolParameter;

  /// Pools served by a method other than `getGachaLog`.
  final Map<String, String> poolApiMethods;

  static const supported = [genshin, starRail, zenless];

  BannerType bannerTypeFor(String code) =>
      bannerTypes[code] ?? BannerType.unknown;

  String bannerNameFor(String code) => bannerNames[code] ?? historyName;

  List<BannerType> get visibleBannerTypes {
    final seen = <BannerType>{};
    return [
      for (final code in bannerCodes)
        if (seen.add(bannerTypeFor(code))) bannerTypeFor(code),
    ];
  }

  BannerType get primaryBannerType => switch (gameId) {
    GameId.genshinImpact => BannerType.characterEvent,
    GameId.honkaiStarRail => BannerType.hsrCharacterEvent,
    GameId.zenlessZoneZero => BannerType.zzzExclusive,
  };

  BannerType get secondaryBannerType => switch (gameId) {
    GameId.genshinImpact => BannerType.weaponEvent,
    GameId.honkaiStarRail => BannerType.hsrLightConeEvent,
    GameId.zenlessZoneZero => BannerType.zzzWEngine,
  };

  BannerType get standardBannerType => switch (gameId) {
    GameId.genshinImpact => BannerType.standard,
    GameId.honkaiStarRail => BannerType.hsrStandard,
    GameId.zenlessZoneZero => BannerType.zzzStable,
  };

  int normalizeRarity(int apiRank) {
    if (gameId != GameId.zenlessZoneZero) return apiRank;
    return switch (apiRank) {
      2 => 3,
      3 => 4,
      4 => 5,
      _ => apiRank,
    };
  }

  int toApiRarity(int domainRarity) {
    if (gameId != GameId.zenlessZoneZero) return domainRarity;
    return switch (domainRarity) {
      3 => 2,
      4 => 3,
      5 => 4,
      _ => domainRarity,
    };
  }

  static HoyoGameProfile forGame(GameId gameId) => switch (gameId) {
    GameId.genshinImpact => genshin,
    GameId.honkaiStarRail => starRail,
    GameId.zenlessZoneZero => zenless,
  };

  static const genshin = HoyoGameProfile(
    gameId: GameId.genshinImpact,
    displayName: 'Genshin Impact',
    historyName: 'Wish History',
    processNames: ['genshinimpact.exe', 'yuanshen.exe'],
    localLowPaths: [
      ['miHoYo', 'Genshin Impact'],
      ['miHoYo', '原神'],
    ],
    logFileNames: ['output_log.txt'],
    logPathPrefix: '',
    allowedApiHosts: {
      'public-operation-hk4e-sg.hoyoverse.com',
      'public-operation-hk4e.mihoyo.com',
    },
    allowedApiMethods: {'getgachalog'},
    defaultGameBiz: 'hk4e_global',
    bannerCodes: ['301', '302', '200', '500'],
    bannerTypes: {
      '100': BannerType.beginner,
      '200': BannerType.standard,
      '301': BannerType.characterEvent,
      '400': BannerType.characterEvent,
      '302': BannerType.weaponEvent,
      '500': BannerType.chronicled,
    },
    bannerNames: {
      '100': "Beginners' Wish",
      '200': 'Standard Wish',
      '301': 'Character Event Wish',
      '400': 'Character Event Wish-2',
      '302': 'Weapon Event Wish',
      '500': 'Chronicled Wish',
    },
  );

  static const starRail = HoyoGameProfile(
    gameId: GameId.honkaiStarRail,
    displayName: 'Honkai: Star Rail',
    historyName: 'Warp History',
    processNames: ['starrail.exe'],
    localLowPaths: [
      ['Cognosphere', 'Star Rail'],
      ['miHoYo', '崩坏：星穹铁道'],
    ],
    logFileNames: ['Player.log', 'Player-prev.log'],
    logPathPrefix: 'Loading player data from ',
    logPathSuffix: 'data.unity3d',
    allowedApiHosts: {
      'public-operation-hkrpg-sg.hoyoverse.com',
      'public-operation-hkrpg.mihoyo.com',
      'api-takumi.mihoyo.com',
    },
    allowedApiMethods: {'getgachalog', 'getldgachalog'},
    defaultGameBiz: 'hkrpg_global',
    bannerCodes: ['11', '12', '21', '22', '1', '2'],
    bannerTypes: {
      '1': BannerType.hsrStandard,
      '2': BannerType.hsrDeparture,
      '11': BannerType.hsrCharacterEvent,
      '12': BannerType.hsrLightConeEvent,
      '21': BannerType.hsrCollaborationCharacter,
      '22': BannerType.hsrCollaborationLightCone,
    },
    bannerNames: {
      '1': 'Stellar Warp',
      '2': 'Departure Warp',
      '11': 'Character Event Warp',
      '12': 'Light Cone Event Warp',
      '21': 'Character Collaboration Warp',
      '22': 'Light Cone Collaboration Warp',
    },
    poolApiMethods: {'21': 'getLdGachaLog', '22': 'getLdGachaLog'},
  );

  static const zenless = HoyoGameProfile(
    gameId: GameId.zenlessZoneZero,
    displayName: 'Zenless Zone Zero',
    historyName: 'Signal Search History',
    processNames: ['zenlesszonezero.exe'],
    localLowPaths: [
      ['Cognosphere', 'Zenless Zone Zero'],
      ['miHoYo', 'ZenlessZoneZero'],
      ['miHoYo', '绝区零'],
    ],
    logFileNames: ['Player.log', 'Player-prev.log'],
    logPathPrefix: '[Subsystems] Discovering subsystems at path ',
    logPathSuffix: '/UnitySubsystems',
    allowedApiHosts: {
      'public-operation-nap-sg.hoyoverse.com',
      'public-operation-nap.mihoyo.com',
    },
    allowedApiMethods: {'getgachalog'},
    defaultGameBiz: 'nap_global',
    bannerCodes: ['2', '3', '102', '103', '1', '5'],
    bannerTypes: {
      '1': BannerType.zzzStable,
      '2': BannerType.zzzExclusive,
      '3': BannerType.zzzWEngine,
      '5': BannerType.zzzBangboo,
      '102': BannerType.zzzExclusiveRescreening,
      '103': BannerType.zzzWEngineReverberation,
    },
    bannerNames: {
      '1': 'Stable Channel',
      '2': 'Exclusive Channel',
      '3': 'W-Engine Channel',
      '5': 'Bangboo Channel',
      '102': 'Exclusive Rescreening',
      '103': 'W-Engine Reverberation',
    },
    poolParameter: 'real_gacha_type',
  );
}
