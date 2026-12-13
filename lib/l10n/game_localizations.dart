import '../domain/games/game_id.dart';
import '../domain/models/banner_type.dart';
import '../domain/models/curious_insights.dart';
import 'generated/app_localizations.dart';

String localizedBannerType(AppLocalizations l10n, BannerType type) =>
    switch (type) {
      BannerType.characterEvent => l10n.characterEvent,
      BannerType.weaponEvent => l10n.weaponEvent,
      BannerType.standard => l10n.standardWish,
      BannerType.chronicled => l10n.chronicledBannerShort,
      BannerType.beginner => l10n.beginnerWish,
      BannerType.hsrCharacterEvent => l10n.hsrCharacterEvent,
      BannerType.hsrLightConeEvent => l10n.hsrLightConeEvent,
      BannerType.hsrCollaborationCharacter => l10n.hsrCollaborationCharacter,
      BannerType.hsrCollaborationLightCone => l10n.hsrCollaborationLightCone,
      BannerType.hsrStandard => l10n.hsrStandard,
      BannerType.hsrDeparture => l10n.hsrDeparture,
      BannerType.zzzExclusive => l10n.zzzExclusive,
      BannerType.zzzWEngine => l10n.zzzWEngine,
      BannerType.zzzStable => l10n.zzzStable,
      BannerType.zzzBangboo => l10n.zzzBangboo,
      BannerType.zzzExclusiveRescreening => l10n.zzzExclusiveRescreening,
      BannerType.zzzWEngineReverberation => l10n.zzzWEngineReverberation,
      BannerType.unknown => l10n.unknownPool,
    };

const _genericStoredBannerNames = <String>{
  "Beginners' Wish",
  'Standard Wish',
  'Character Event Wish',
  'Character Event Wish-2',
  'Weapon Event Wish',
  'Chronicled Wish',
  'Stellar Warp',
  'Departure Warp',
  'Character Event Warp',
  'Light Cone Event Warp',
  'Character Collaboration Warp',
  'Light Cone Collaboration Warp',
  'Stable Channel',
  'Exclusive Channel',
  'W-Engine Channel',
  'Bangboo Channel',
  'Exclusive Rescreening',
  'W-Engine Reverberation',
};

String localizedWishBannerName(
  AppLocalizations l10n,
  BannerType type,
  String? storedName,
) {
  if (storedName == null ||
      storedName.trim().isEmpty ||
      _genericStoredBannerNames.contains(storedName.trim())) {
    return localizedBannerType(l10n, type);
  }
  return storedName;
}

String localizedChroniclesTitle(AppLocalizations l10n, GameId gameId) =>
    switch (gameId) {
      GameId.genshinImpact => l10n.teyvatChronicles,
      GameId.honkaiStarRail => l10n.astralExpressChronicles,
      GameId.zenlessZoneZero => l10n.newEriduChronicles,
    };

String localizedChroniclesSubtitle(AppLocalizations l10n, GameId gameId) =>
    switch (gameId) {
      GameId.genshinImpact => l10n.teyvatChroniclesSubtitle,
      GameId.honkaiStarRail => l10n.astralExpressChroniclesSubtitle,
      GameId.zenlessZoneZero => l10n.newEriduChroniclesSubtitle,
    };

({String title, String subtitle}) localizedPlayerTitle(
  AppLocalizations l10n,
  PlayerTitleKind kind,
  GameId gameId,
) {
  if (gameId != GameId.genshinImpact) {
    return switch (kind) {
      PlayerTitleKind.noviceExplorer => (
        title: l10n.noviceExplorerTitle,
        subtitle: l10n.noviceExplorerNeutralSubtitle,
      ),
      PlayerTitleKind.celestiaChosen => (
        title: l10n.fortunesFavoriteTitle,
        subtitle: l10n.fortunesFavoriteSubtitle,
      ),
      PlayerTitleKind.honoraryBennett => (
        title: l10n.unshakenSpiritTitle,
        subtitle: l10n.unshakenSpiritSubtitle,
      ),
      PlayerTitleKind.earlyPityMaster => (
        title: l10n.earlyPityMasterTitle,
        subtitle: l10n.earlyPityMasterSubtitle,
      ),
      PlayerTitleKind.hardPityVip => (
        title: l10n.hardPityVipTitle,
        subtitle: l10n.hardPityNeutralSubtitle,
      ),
      PlayerTitleKind.destinyTraveler => (
        title: l10n.fortuneVoyagerTitle,
        subtitle: l10n.fortuneVoyagerSubtitle,
      ),
    };
  }

  return switch (kind) {
    PlayerTitleKind.noviceExplorer => (
      title: l10n.noviceExplorerTitle,
      subtitle: l10n.noviceExplorerSubtitle,
    ),
    PlayerTitleKind.celestiaChosen => (
      title: l10n.celestiaChosenTitle,
      subtitle: l10n.celestiaChosenSubtitle,
    ),
    PlayerTitleKind.honoraryBennett => (
      title: l10n.honoraryBennettTitle,
      subtitle: l10n.honoraryBennettSubtitle,
    ),
    PlayerTitleKind.earlyPityMaster => (
      title: l10n.earlyPityMasterTitle,
      subtitle: l10n.earlyPityMasterSubtitle,
    ),
    PlayerTitleKind.hardPityVip => (
      title: l10n.hardPityVipTitle,
      subtitle: l10n.hardPityVipSubtitle,
    ),
    PlayerTitleKind.destinyTraveler => (
      title: l10n.destinyTravelerTitle,
      subtitle: l10n.destinyTravelerSubtitle,
    ),
  };
}

String localizedWalletTitle(AppLocalizations l10n, GameId gameId) =>
    switch (gameId) {
      GameId.genshinImpact => l10n.teyvatWallet,
      GameId.honkaiStarRail => l10n.astralExpressWallet,
      GameId.zenlessZoneZero => l10n.newEriduWallet,
    };

String localizedCurrencyName(AppLocalizations l10n, GameId gameId) =>
    switch (gameId) {
      GameId.genshinImpact => l10n.primogemName,
      GameId.honkaiStarRail => l10n.stellarJadeName,
      GameId.zenlessZoneZero => l10n.polychromeName,
    };

String localizedMonthlyPassName(AppLocalizations l10n, GameId gameId) =>
    switch (gameId) {
      GameId.genshinImpact => l10n.welkinMoonName,
      GameId.honkaiStarRail => l10n.expressSupplyPassName,
      GameId.zenlessZoneZero => l10n.interKnotMembershipName,
    };
