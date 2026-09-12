import '../../../domain/models/banner_type.dart';
import '../../../domain/models/wish.dart';
import '../../../domain/games/game_id.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../reference/server_time_helper.dart';

class GachaResponseMapper {
  GachaResponseMapper._();

  static Wish mapRawItemToWish({
    required Map<String, dynamic> raw,
    required String accountInternalId,
    required String importSessionId,
    ServerRegion region = ServerRegion.america,
    String? rawLang,
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) {
    final rawId = raw['id'].toString();
    final rawGachaType = raw['gacha_type'].toString();
    final rawRankType = raw['rank_type'].toString();
    final rawTime = raw['time'] as String;
    final rawName = raw['name'] as String;
    final rawItemId = raw['item_id']?.toString();
    final rawItemType = (raw['item_type'] ?? '').toString();

    final parsedTimeUtc = ServerTimeHelper.parseApiServerTimeToUtc(
      rawTime,
      region: region,
    );

    return Wish(
      gameId: profile.gameId,
      id: 'pull_${profile.gameId.storageKey}_${accountInternalId}_$rawId',
      accountId: accountInternalId,
      externalWishId: rawId,
      time: parsedTimeUtc,
      itemName: rawName,
      itemId: (rawItemId != null && rawItemId.isNotEmpty) ? rawItemId : null,
      itemType: mapItemType(rawItemType),
      rarity: profile.normalizeRarity(int.tryParse(rawRankType) ?? 3),
      gachaType: rawGachaType,
      bannerType: mapBannerType(rawGachaType, profile: profile),
      bannerId: raw['gacha_id']?.toString(),
      bannerName: bannerDisplayName(rawGachaType, profile: profile),
      source: WishSource.automatic,
      importSessionId: importSessionId,
      rawLang: rawLang ?? (raw['lang'] as String?),
      pity: 0, // Recalculated accurately by PityCalculator during repository insertion
      createdAt: DateTime.now().toUtc(),
    );
  }

  static WishItemType mapItemType(String itemType) {
    final lower = itemType.toLowerCase();
    if (lower.contains('character') ||
        lower.contains('personaje') ||
        lower.contains('personnage') ||
        lower.contains('figur') ||
        lower.contains('персонаж') ||
        lower.contains('角色') ||
        lower.contains('キャラクター')) {
      return WishItemType.character;
    }
    if (lower.contains('bangboo') || lower.contains('邦布')) {
      return WishItemType.companion;
    }
    return WishItemType.weapon;
  }

  static BannerType mapBannerType(
    String gachaType, {
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) {
    if (profile.gameId != GameId.genshinImpact) {
      return profile.bannerTypeFor(gachaType);
    }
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
        return BannerType.unknown;
    }
  }

  static String bannerDisplayName(
    String gachaType, {
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) {
    if (profile.gameId != GameId.genshinImpact) {
      return profile.bannerNameFor(gachaType);
    }
    switch (gachaType) {
      case '301':
        return 'Character Event Wish';
      case '400':
        return 'Character Event Wish-2';
      case '302':
        return 'Weapon Event Wish';
      case '200':
        return 'Standard Wish';
      case '500':
        return 'Chronicled Wish';
      case '100':
        return 'Beginners\' Wish';
      default:
        return 'Wish';
    }
  }
}
