enum BannerType {
  characterEvent,
  weaponEvent,
  standard,
  chronicled,
  beginner;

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
    }
  }
}
