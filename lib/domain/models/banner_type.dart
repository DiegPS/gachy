enum BannerType {
  characterEvent,
  weaponEvent,
  standard,
  chronicled,
  beginner,
  hsrCharacterEvent,
  hsrLightConeEvent,
  hsrCollaborationCharacter,
  hsrCollaborationLightCone,
  hsrStandard,
  hsrDeparture,
  zzzExclusive,
  zzzWEngine,
  zzzStable,
  zzzBangboo,
  zzzExclusiveRescreening,
  zzzWEngineReverberation,
  unknown;

  bool get isLimitedPrimary => switch (this) {
    BannerType.characterEvent ||
    BannerType.hsrCharacterEvent ||
    BannerType.hsrCollaborationCharacter ||
    BannerType.zzzExclusive ||
    BannerType.zzzExclusiveRescreening => true,
    _ => false,
  };

  bool get isEquipmentEvent => switch (this) {
    BannerType.weaponEvent ||
    BannerType.hsrLightConeEvent ||
    BannerType.hsrCollaborationLightCone ||
    BannerType.zzzWEngine ||
    BannerType.zzzWEngineReverberation => true,
    _ => false,
  };

  bool get isGenshin => switch (this) {
    BannerType.characterEvent ||
    BannerType.weaponEvent ||
    BannerType.standard ||
    BannerType.chronicled ||
    BannerType.beginner => true,
    _ => false,
  };

  String get displayName {
    switch (this) {
      case BannerType.characterEvent:
        return 'Character Event';
      case BannerType.weaponEvent:
        return 'Weapon Event';
      case BannerType.standard:
        return 'Standard Wish';
      case BannerType.chronicled:
        return 'Chronicled Wish';
      case BannerType.beginner:
        return 'Beginner Wish';
      case BannerType.hsrCharacterEvent:
        return 'Character Event Warp';
      case BannerType.hsrLightConeEvent:
        return 'Light Cone Event Warp';
      case BannerType.hsrCollaborationCharacter:
        return 'Character Collaboration Warp';
      case BannerType.hsrCollaborationLightCone:
        return 'Light Cone Collaboration Warp';
      case BannerType.hsrStandard:
        return 'Stellar Warp';
      case BannerType.hsrDeparture:
        return 'Departure Warp';
      case BannerType.zzzExclusive:
        return 'Exclusive Channel';
      case BannerType.zzzWEngine:
        return 'W-Engine Channel';
      case BannerType.zzzStable:
        return 'Stable Channel';
      case BannerType.zzzBangboo:
        return 'Bangboo Channel';
      case BannerType.zzzExclusiveRescreening:
        return 'Exclusive Rescreening';
      case BannerType.zzzWEngineReverberation:
        return 'W-Engine Reverberation';
      case BannerType.unknown:
        return 'Unknown pool';
    }
  }

  int get hardPity {
    switch (this) {
      case BannerType.characterEvent:
        return 90;
      case BannerType.weaponEvent:
        return 80;
      case BannerType.standard:
        return 90;
      case BannerType.chronicled:
        return 90;
      case BannerType.beginner:
        return 20;
      case BannerType.hsrCharacterEvent:
      case BannerType.hsrCollaborationCharacter:
      case BannerType.hsrStandard:
        return 90;
      case BannerType.hsrLightConeEvent:
      case BannerType.hsrCollaborationLightCone:
        return 80;
      case BannerType.hsrDeparture:
        return 50;
      case BannerType.zzzExclusive:
      case BannerType.zzzExclusiveRescreening:
      case BannerType.zzzStable:
        return 90;
      case BannerType.zzzWEngine:
      case BannerType.zzzWEngineReverberation:
        return 80;
      case BannerType.zzzBangboo:
        return 80;
      case BannerType.unknown:
        return 0;
    }
  }

  int get softPity {
    switch (this) {
      case BannerType.characterEvent:
        return 74;
      case BannerType.weaponEvent:
        return 63;
      case BannerType.standard:
        return 74;
      case BannerType.chronicled:
        return 74;
      case BannerType.beginner:
        return 10;
      case BannerType.hsrCharacterEvent:
      case BannerType.hsrCollaborationCharacter:
      case BannerType.hsrStandard:
        return 74;
      case BannerType.hsrLightConeEvent:
      case BannerType.hsrCollaborationLightCone:
        return 66;
      case BannerType.hsrDeparture:
        return 50;
      case BannerType.zzzExclusive:
      case BannerType.zzzExclusiveRescreening:
      case BannerType.zzzStable:
        return 74;
      case BannerType.zzzWEngine:
      case BannerType.zzzWEngineReverberation:
        return 64;
      case BannerType.zzzBangboo:
        return 65;
      case BannerType.unknown:
        return 0;
    }
  }

  static BannerType fromGachaType(String gachaType) {
    switch (gachaType) {
      case '301':
      case '400':
        return BannerType.characterEvent;
      case '302':
        return BannerType.weaponEvent;
      case '200':
        return BannerType.standard;
      case '500':
        return BannerType.chronicled;
      case '100':
        return BannerType.beginner;
      default:
        return BannerType.characterEvent;
    }
  }

  String get gachaTypeCode {
    switch (this) {
      case BannerType.characterEvent:
        return '301';
      case BannerType.weaponEvent:
        return '302';
      case BannerType.standard:
        return '200';
      case BannerType.chronicled:
        return '500';
      case BannerType.beginner:
        return '100';
      case BannerType.hsrCharacterEvent:
        return '11';
      case BannerType.hsrLightConeEvent:
        return '12';
      case BannerType.hsrCollaborationCharacter:
        return '21';
      case BannerType.hsrCollaborationLightCone:
        return '22';
      case BannerType.hsrStandard:
        return '1';
      case BannerType.hsrDeparture:
        return '2';
      case BannerType.zzzExclusive:
        return '2';
      case BannerType.zzzWEngine:
        return '3';
      case BannerType.zzzStable:
        return '1';
      case BannerType.zzzBangboo:
        return '5';
      case BannerType.zzzExclusiveRescreening:
        return '102';
      case BannerType.zzzWEngineReverberation:
        return '103';
      case BannerType.unknown:
        return '';
    }
  }
}
