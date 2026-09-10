import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/wish.dart';
import '../models/game_asset_binding.dart';
import 'remote_asset_index_source.dart';

/// Fetches current public static reference dictionaries from Enka's open repository
/// and maps canonical item IDs to internal UI_* engine asset identifiers.
/// Performs ZERO player profile or UID queries.
class EnkaRemoteAssetIndexSource implements RemoteAssetIndexSource {
  final http.Client _client;
  final Uri avatarsUri;
  final Uri weaponsUri;

  static const int maxResponseSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const Duration requestTimeout = Duration(seconds: 10);

  EnkaRemoteAssetIndexSource({
    http.Client? client,
    Uri? avatarsUri,
    Uri? weaponsUri,
  }) : _client = client ?? http.Client(),
       avatarsUri =
           avatarsUri ??
           Uri.parse(
             'https://raw.githubusercontent.com/EnkaNetwork/API-docs/master/store/gi/avatars.json',
           ),
       weaponsUri =
           weaponsUri ??
           Uri.parse(
             'https://raw.githubusercontent.com/EnkaNetwork/API-docs/master/store/gi/weapons.json',
           );

  @override
  String get sourceId => 'enka_remote_reference';

  @override
  Future<Map<String, GameAssetBinding>?> fetchCurrentIndex() async {
    try {
      final avatarsFuture = _fetchAndParseAvatars();
      final weaponsFuture = _fetchAndParseWeapons();

      final results = await Future.wait([avatarsFuture, weaponsFuture]);
      final avatarBindings = results[0];
      final weaponBindings = results[1];

      if (avatarBindings == null && weaponBindings == null) {
        return null;
      }

      final combined = <String, GameAssetBinding>{};
      if (avatarBindings != null) {
        combined.addAll(avatarBindings);
      }
      if (weaponBindings != null) {
        combined.addAll(weaponBindings);
      }

      return combined.isEmpty ? null : combined;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, GameAssetBinding>?> _fetchAndParseAvatars() async {
    try {
      final response = await _client
          .get(
            avatarsUri,
            headers: {'Accept': 'application/json', 'User-Agent': 'Wishi/1.0'},
          )
          .timeout(requestTimeout);

      if (response.statusCode != 200) return null;
      if (response.bodyBytes.length > maxResponseSizeBytes) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final result = <String, GameAssetBinding>{};

      for (final entry in decoded.entries) {
        final id = entry.key.trim();
        if (id.isEmpty) continue;

        final val = entry.value;
        if (val is! Map<String, dynamic>) continue;

        final sideIcon = val['SideIconName'] as String?;
        if (sideIcon == null || sideIcon.isEmpty) continue;

        // Normalize /ui/UI_AvatarIcon_Side_Ayaka.png -> UI_AvatarIcon_Ayaka
        var cleanAsset = sideIcon.replaceAll('/ui/', '').replaceAll('.png', '');
        cleanAsset = cleanAsset.replaceFirst(
          'UI_AvatarIcon_Side_',
          'UI_AvatarIcon_',
        );

        if (!cleanAsset.startsWith('UI_AvatarIcon_')) continue;

        final qualityStr = val['QualityType'] as String?;
        final rarity = qualityStr == 'QUALITY_ORANGE' ? 5 : 4;

        result[id] = GameAssetBinding(
          canonicalItemId: id,
          internalAssetName: cleanAsset,
          itemType: WishItemType.character,
          rarity: rarity,
          sourceProvider: sourceId,
        );
      }

      return result;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, GameAssetBinding>?> _fetchAndParseWeapons() async {
    try {
      final response = await _client
          .get(
            weaponsUri,
            headers: {'Accept': 'application/json', 'User-Agent': 'Wishi/1.0'},
          )
          .timeout(requestTimeout);

      if (response.statusCode != 200) return null;
      if (response.bodyBytes.length > maxResponseSizeBytes) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final result = <String, GameAssetBinding>{};

      for (final entry in decoded.entries) {
        final id = entry.key.trim();
        if (id.isEmpty) continue;

        final val = entry.value;
        if (val is! Map<String, dynamic>) continue;

        final icon = val['Icon'] as String?;
        if (icon == null || icon.isEmpty) continue;

        // Normalize /ui/UI_EquipIcon_Sword_Blunt.png -> UI_EquipIcon_Sword_Blunt
        final cleanAsset = icon.replaceAll('/ui/', '').replaceAll('.png', '');
        if (!cleanAsset.startsWith('UI_EquipIcon_')) continue;

        final rarity = val['Rarity'] as int? ?? 3;

        result[id] = GameAssetBinding(
          canonicalItemId: id,
          internalAssetName: cleanAsset,
          itemType: WishItemType.weapon,
          rarity: rarity,
          sourceProvider: sourceId,
        );
      }

      return result;
    } catch (_) {
      return null;
    }
  }
}
