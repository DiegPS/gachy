import '../../../../domain/models/banner_type.dart';
import '../../../../domain/games/game_id.dart';
import '../../../../domain/games/hoyo_game_profile.dart';
import '../../../../domain/models/wish.dart';
import '../models/uigf_42_hk4e_wish.dart';
import '../models/uigf_42_game_account.dart';
import 'uigf_time_mapper.dart';

/// Bidirectional mapping between UIGF 4.2 DTOs and internal domain models.
class UigfDomainMapper {
  UigfDomainMapper._();

  /// Maps an incoming UIGF 4.2 wish record to an internal domain [Wish].
  static Wish toDomainWish(
    Uigf42Hk4eWish uigfWish, {
    required String accountId,
    required int timezoneOffsetHours,
    String? importSessionId,
    String? lang,
  }) {
    final utcTime = UigfTimeMapper.parseToUtc(
      uigfWish.time,
      timezoneOffsetHours,
    );
    final isWeapon = uigfWish.itemType?.toLowerCase() == 'weapon';
    final rarity = int.tryParse(uigfWish.rankType ?? '3') ?? 3;

    final rawItemId = uigfWish.itemId.trim().isNotEmpty
        ? uigfWish.itemId.trim()
        : null;

    ResolvedWishIdentity? identity;
    if (rawItemId != null) {
      identity = ResolvedWishIdentity(
        rawItemId: rawItemId,
        canonicalItemId: rawItemId,
        canonicalName: uigfWish.name ?? '',
        resolutionSource: IdentityResolutionSource.api,
        catalogVersion: 1,
      );
    }

    final bannerType = BannerType.fromGachaType(
      uigfWish.uigfGachaType.isNotEmpty
          ? uigfWish.uigfGachaType
          : uigfWish.gachaType,
    );

    return Wish(
      gameId: GameId.genshinImpact,
      id: 'uigf_genshin_${accountId}_${uigfWish.id}',
      accountId: accountId,
      externalWishId: uigfWish.id,
      time: utcTime,
      itemName:
          uigfWish.name ??
          (isWeapon ? 'Weapon $rawItemId' : 'Character $rawItemId'),
      itemId: rawItemId,
      resolvedIdentity: identity,
      itemType: isWeapon ? WishItemType.weapon : WishItemType.character,
      rarity: rarity,
      gachaType: uigfWish.gachaType.isNotEmpty
          ? uigfWish.gachaType
          : bannerType.gachaTypeCode,
      bannerType: bannerType,
      source: WishSource.uigf,
      importSessionId: importSessionId,
      rawLang: lang,
      pity: 0,
      createdAt: DateTime.now().toUtc(),
    );
  }

  static Wish gamePullToDomain(
    Uigf42GamePull pull, {
    required GameId gameId,
    required String accountId,
    required int timezoneOffsetHours,
    String? importSessionId,
    String? lang,
  }) {
    final profile = HoyoGameProfile.forGame(gameId);
    final rawItemType = pull.itemType ?? '';
    return Wish(
      gameId: gameId,
      id: 'uigf_${gameId.storageKey}_${accountId}_${pull.id}',
      accountId: accountId,
      externalWishId: pull.id,
      time: UigfTimeMapper.parseToUtc(pull.time, timezoneOffsetHours),
      itemName: pull.name ?? 'Item ${pull.itemId}',
      itemId: pull.itemId.isEmpty ? null : pull.itemId,
      itemType: _itemType(rawItemType),
      rarity: profile.normalizeRarity(int.tryParse(pull.rankType ?? '') ?? 3),
      gachaType: pull.gachaType,
      bannerType: profile.bannerTypeFor(pull.gachaType),
      bannerId: pull.gachaId,
      bannerName: profile.bannerNameFor(pull.gachaType),
      source: WishSource.uigf,
      importSessionId: importSessionId,
      rawLang: lang,
      pity: 0,
      createdAt: DateTime.now().toUtc(),
    );
  }

  static Uigf42GamePull gamePullToUigf(
    Wish wish, {
    required int timezoneOffsetHours,
  }) => Uigf42GamePull(
    gachaId: wish.bannerId,
    gachaType: wish.gachaType,
    itemId: wish.resolvedIdentity?.canonicalItemId ?? wish.itemId ?? '',
    time: UigfTimeMapper.formatFromUtc(wish.time, timezoneOffsetHours),
    name: wish.itemName,
    itemType: switch (wish.itemType) {
      WishItemType.character => 'Character',
      WishItemType.weapon => 'Weapon',
      WishItemType.companion => 'Bangboo',
    },
    rankType: HoyoGameProfile.forGame(
      wish.gameId,
    ).toApiRarity(wish.rarity).toString(),
    id: wish.externalWishId ?? wish.id.split('_').last,
  );

  static WishItemType _itemType(String raw) {
    final value = raw.toLowerCase();
    if (value.contains('bangboo') || value.contains('邦布')) {
      return WishItemType.companion;
    }
    return value.contains('character') ||
            value.contains('agent') ||
            value.contains('角色') ||
            value.contains('代理人')
        ? WishItemType.character
        : WishItemType.weapon;
  }

  /// Maps an internal domain [Wish] to a UIGF 4.2 DTO.
  /// Reports [hasUnresolvedItemId] as true if neither canonical nor raw item ID is available.
  static ({Uigf42Hk4eWish uigfWish, bool hasUnresolvedItemId}) toUigfWish(
    Wish wish, {
    required int timezoneOffsetHours,
  }) {
    final uigfTime = UigfTimeMapper.formatFromUtc(
      wish.time,
      timezoneOffsetHours,
    );

    // Resolve item_id strictly without inventing display names
    final String resolvedId =
        wish.resolvedIdentity?.canonicalItemId ?? wish.rawItemId ?? '';
    final bool isUnresolved = resolvedId.isEmpty;

    // Preserve raw gachaType (e.g. 400 remains 400 in raw gacha_type, 301 in uigf_gacha_type)
    final String rawGachaType = wish.gachaType.isNotEmpty
        ? wish.gachaType
        : wish.bannerType.gachaTypeCode;
    final String uigfGachaType = wish.bannerType.gachaTypeCode;

    final uigfWish = Uigf42Hk4eWish(
      uigfGachaType: uigfGachaType,
      gachaType: rawGachaType,
      itemId: resolvedId,
      count: '1',
      time: uigfTime,
      name: wish.itemName,
      itemType: switch (wish.itemType) {
        WishItemType.character => 'Character',
        WishItemType.weapon => 'Weapon',
        WishItemType.companion => 'Bangboo',
      },
      rankType: wish.rarity.toString(),
      id: wish.externalWishId ?? wish.id.replaceAll('uigf_', ''),
    );

    return (uigfWish: uigfWish, hasUnresolvedItemId: isUnresolved);
  }
}
