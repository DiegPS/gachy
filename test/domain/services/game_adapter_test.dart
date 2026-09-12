import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/games/genshin/genshin_game_adapter.dart';
import 'package:gachy/domain/games/game_id.dart';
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
    test('registers only the implemented Genshin adapter', () {
      final adapter = GenshinGameAdapter(localGameBridge: _BridgeStub());
      final registry = GameAdapterRegistry([adapter]);

      expect(registry.supports(GameId.genshinImpact), isTrue);
      expect(registry.supports(GameId.honkaiStarRail), isFalse);
      expect(registry.supports(GameId.zenlessZoneZero), isFalse);
      expect(registry.require(GameId.genshinImpact), same(adapter));
      expect(
        () => registry.require(GameId.honkaiStarRail),
        throwsUnsupportedError,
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
