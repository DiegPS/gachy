import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/games/genshin/genshin_game_adapter.dart';
import 'package:gachy/data/games/hoyo/hoyo_game_adapter.dart';
import 'package:gachy/domain/games/game_id.dart';
import 'package:gachy/domain/games/hoyo_game_profile.dart';
import 'package:gachy/domain/models/banner_type.dart';
import 'package:gachy/domain/models/game_detection_result.dart';
import 'package:gachy/domain/models/import_result.dart';
import 'package:gachy/domain/services/game_adapter.dart';
import 'package:gachy/domain/services/local_game_bridge.dart';

class _BridgeStub implements LocalGameBridge {
  @override
  Future<GameDetectionResult> checkGameStatus() async {
    return const GameDetectionResult(
      isGameRunning: false,
      isLogFound: false,
      isCacheFound: false,
      isWishHistoryAvailable: false,
    );
  }

  @override
  Future<ImportResult> importWishes({
    onProgress,
    bool fullRescan = false,
    cancellationToken,
    LocalImportIntent intent = LocalImportIntent.synchronizeSelectedAccount,
  }) async {
    return const ImportResult();
  }
}

void main() {
  group('GameAdapterRegistry', () {
    test('registers the three implemented HoYoverse adapters', () {
      final genshin = GenshinGameAdapter(localGameBridge: _BridgeStub());
      final hsr = HoyoGameAdapter(
        profile: HoyoGameProfile.starRail,
        localGameBridge: _BridgeStub(),
      );
      final zzz = HoyoGameAdapter(
        profile: HoyoGameProfile.zenless,
        localGameBridge: _BridgeStub(),
      );
      final registry = GameAdapterRegistry([genshin, hsr, zzz]);

      expect(registry.supports(GameId.genshinImpact), isTrue);
      expect(registry.supports(GameId.honkaiStarRail), isTrue);
      expect(registry.supports(GameId.zenlessZoneZero), isTrue);
      expect(registry.require(GameId.genshinImpact), same(genshin));
      expect(registry.require(GameId.honkaiStarRail), same(hsr));
      expect(registry.require(GameId.zenlessZoneZero), same(zzz));
      expect(registry.supportedGames, hasLength(3));
    });

    test('models Star Rail collaboration pity as independent pools', () {
      final descriptor = HoyoGameAdapter(
        profile: HoyoGameProfile.starRail,
        localGameBridge: _BridgeStub(),
      ).descriptor;

      expect(
        HoyoGameProfile.starRail.bannerTypeFor('21'),
        BannerType.hsrCollaborationCharacter,
      );
      expect(
        HoyoGameProfile.starRail.bannerTypeFor('22'),
        BannerType.hsrCollaborationLightCone,
      );
      expect(
        HoyoGameProfile.starRail.bannerTypeFor('21'),
        isNot(HoyoGameProfile.starRail.bannerTypeFor('11')),
      );
      expect(
        descriptor.pools.map((pool) => pool.code),
        containsAll(['21', '22']),
      );
      expect(
        HoyoGameProfile.starRail.standardBannerType,
        BannerType.hsrStandard,
      );
    });

    test(
      'exposes Genshin behavior through descriptors, not shared constants',
      () {
        final descriptor = GenshinGameAdapter(localGameBridge: _BridgeStub())
            .descriptor;

        expect(descriptor.vocabulary.pullPlural, 'Wishes');
        expect(descriptor.pools.map((pool) => pool.code), contains('301'));
        expect(
          descriptor.resources
              .singleWhere((item) => item.id == 'primogems')
              .unitsPerPull,
          160,
        );
        expect(descriptor.transferFormats, contains('uigf_4_2'));
      },
    );

    test('rejects duplicate adapters for the same game', () {
      final first = GenshinGameAdapter(localGameBridge: _BridgeStub());
      final second = GenshinGameAdapter(localGameBridge: _BridgeStub());

      expect(() => GameAdapterRegistry([first, second]), throwsArgumentError);
    });
  });
}
