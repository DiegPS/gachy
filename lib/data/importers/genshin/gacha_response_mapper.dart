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
    String? requestedPool,
  }) {
    final rawId = raw['id'].toString();
    var rawGachaType = raw['gacha_type'].toString();
    // Trust the requested pool when the record carries an unknown code;
    // otherwise the pull would leave every pity chain.
    if (requestedPool != null &&
        !profile.bannerTypes.containsKey(rawGachaType) &&
        profile.bannerTypes.containsKey(requestedPool)) {
      rawGachaType = requestedPool;
    }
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
      itemType: mapItemType(
        rawItemType,
        gameId: profile.gameId,
        itemId: rawItemId,
      ),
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

  /// Classifies an item from its localized type name.
  ///
  /// The API answers in the player's client language, so names that are not
  /// recognized fall back to the official ID ranges of each game.
  static WishItemType mapItemType(
    String itemType, {
    GameId gameId = GameId.genshinImpact,
    String? itemId,
  }) {
    final lower = itemType.toLowerCase();
    const companions = ['bangboo', 'bangbú', 'bangbu', '邦布', 'ボンプ', '방부'];
    if (companions.any(lower.contains)) return WishItemType.companion;

    const characters = [
      'character',
      'personaje',
      'personagem',
      'personaggio',
      'personnage',
      'figur',
      'karakter',
      'nhân vật',
      'персонаж',
      '角色',
      'キャラクター',
      '캐릭터',
      'agent',
      'agente',
      'агент',
      '代理人',
      'エージェント',
      '에이전트',
    ];
    if (characters.any(lower.contains)) return WishItemType.character;

    const weapons = [
      'weapon',
      'light cone',
      'w-engine',
      '武器',
      '光锥',
      '光錐',
      '音擎',
    ];
    if (weapons.any(lower.contains)) return WishItemType.weapon;

    final id = itemId?.trim() ?? '';
    if (int.tryParse(id) != null) {
      switch (gameId) {
        case GameId.genshinImpact:
          if (id.length == 8) return WishItemType.character;
        case GameId.honkaiStarRail:
          if (id.length == 4) return WishItemType.character;
        case GameId.zenlessZoneZero:
          if (id.length == 4) return WishItemType.character;
          if (id.length == 5 && id.startsWith('5')) {
            return WishItemType.companion;
          }
      }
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
