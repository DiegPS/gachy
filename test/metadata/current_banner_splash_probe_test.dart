@Tags(['live-network'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/metadata/cache/disk_visual_asset_cache.dart';
import 'package:wish_tracker/data/metadata/visual_metadata_service.dart';
import 'package:wish_tracker/domain/models/wish.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  test('resolves current character and weapon artwork end to end', () async {
    final directory = Directory.systemTemp.createTempSync(
      'wish_tracker_current_banner_splash_',
    );
    try {
      final service = VisualMetadataService(
        cache: DiskVisualAssetCache(customBaseDir: directory),
      );

      for (final character in const [
        (id: '10000120', name: 'Flins'),
        (id: '10000116', name: 'Ineffa'),
      ]) {
        final file = await service.resolveSplashFile(
          canonicalItemId: character.id,
          fallbackName: character.name,
          itemType: WishItemType.character,
          rarity: 5,
        );

        expect(file, isNotNull, reason: '${character.name} splash was null');
        expect(file!.existsSync(), isTrue);
        expect(file.lengthSync(), greaterThan(1000));
      }

      for (final weapon in const [
        (id: '13516', name: 'Bloodsoaked Ruins'),
        (id: '13515', name: 'Fractured Halo'),
        (id: '14522', name: 'Nocturno tras el Velo'),
      ]) {
        final file = await service.resolveSplashFile(
          canonicalItemId: weapon.id,
          fallbackName: weapon.name,
          itemType: WishItemType.weapon,
          rarity: 5,
        );

        expect(file, isNotNull, reason: '${weapon.name} artwork was null');
        expect(file!.existsSync(), isTrue);
        expect(file.lengthSync(), greaterThan(1000));
      }
    } finally {
      directory.deleteSync(recursive: true);
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
