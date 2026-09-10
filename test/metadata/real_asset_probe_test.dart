// ignore_for_file: avoid_print
@Tags(['live-network'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'package:wish_tracker/data/metadata/cache/disk_visual_asset_cache.dart';
import 'package:wish_tracker/data/metadata/index/enka_asset_index_provider.dart';
import 'package:wish_tracker/data/metadata/models/visual_asset_type.dart';
import 'package:wish_tracker/data/metadata/origins/enka_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/origins/nanoka_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/origins/project_amber_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/resolver/visual_asset_resolver.dart';
import 'package:wish_tracker/data/metadata/visual_metadata_service.dart';
import 'package:wish_tracker/domain/models/wish.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  test('Real live current characters probe across multi-origin failover chain', () async {
    final tempProbeDir = Directory.systemTemp.createTempSync(
      'wish_tracker_current_probe_',
    );
    try {
      final indexProvider = EnkaAssetIndexProvider();
      await indexProvider.initialize();

      // Ensure origins in prioritized order: Project Amber, Enka, Nanoka
      final resolver = VisualAssetResolver(
        origins: [
          const ProjectAmberVisualAssetOrigin(),
          const EnkaVisualAssetOrigin(),
          const NanokaVisualAssetOrigin(),
        ],
      );

      final cache = DiskVisualAssetCache(customBaseDir: tempProbeDir);
      final service = VisualMetadataService(
        indexProvider: indexProvider,
        resolver: resolver,
        cache: cache,
      );

      final probeTargets = [
        {
          'name': 'Varesa',
          'id': '10000111',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Skirk',
          'id': '10000114',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Columbina',
          'id': '10000125',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Zibai',
          'id': '10000126',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Linnéa',
          'id': '10000130',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Odette',
          'id': '10000150',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Kamisato Ayaka',
          'id': '10000002',
          'type': WishItemType.character,
          'rarity': 5,
        },
        {
          'name': 'Staff of Homa',
          'id': '13501',
          'type': WishItemType.weapon,
          'rarity': 5,
        },
        {
          'name': 'Debate Club',
          'id': '12305',
          'type': WishItemType.weapon,
          'rarity': 3,
        },
      ];

      final client = http.Client();
      int successCount = 0;

      print(
        '\n================== CURRENT CHARACTERS & CONTENT PROBE REPORT ==================',
      );

      for (final target in probeTargets) {
        final name = target['name'] as String;
        final id = target['id'] as String;
        final type = target['type'] as WishItemType;
        final rarity = target['rarity'] as int;

        // Stage 1: Asset Index resolution check
        final binding = await indexProvider.getBinding(
          id,
          fallbackName: name,
          itemType: type,
          rarity: rarity,
        );
        if (binding == null) {
          print('Item: $name ($id)');
          print(
            '  [FAIL STAGE 1 - ASSET INDEX]: Canonical ID not found in index and could not be derived.\n',
          );
          continue;
        }

        // Test each origin directly for transparent reporting
        final amberUri = const ProjectAmberVisualAssetOrigin().buildUri(
          internalAssetName: binding.internalAssetName,
          type: VisualAssetType.icon,
        );
        final enkaUri = const EnkaVisualAssetOrigin().buildUri(
          internalAssetName: binding.internalAssetName,
          type: VisualAssetType.icon,
        );
        final nanokaUri = const NanokaVisualAssetOrigin().buildUri(
          internalAssetName: binding.internalAssetName,
          type: VisualAssetType.icon,
        );

        int amberStatus = 0;
        int enkaStatus = 0;
        int nanokaStatus = 0;

        try {
          final res = await client
              .head(amberUri)
              .timeout(const Duration(seconds: 5));
          amberStatus = res.statusCode;
        } catch (_) {}

        try {
          final res = await client
              .head(enkaUri)
              .timeout(const Duration(seconds: 5));
          enkaStatus = res.statusCode;
        } catch (_) {}

        try {
          final res = await client
              .head(nanokaUri)
              .timeout(const Duration(seconds: 5));
          nanokaStatus = res.statusCode;
        } catch (_) {}

        // Stage 2: High-level end-to-end resolution via Service (coordinates Failover Chain & Disk Cache)
        final file = await service.resolveIconFile(
          canonicalItemId: id,
          fallbackName: name,
          itemType: type,
          rarity: rarity,
        );

        if (file == null || !file.existsSync()) {
          print('Item: $name ($id)');
          print('  - internalAssetName: ${binding.internalAssetName}');
          print('  - asset-index source: ${binding.sourceProvider}');
          print('  - Origin A (project_amber): $amberStatus');
          print('  - Origin B (enka): $enkaStatus');
          print('  - Origin C (nanoka): $nanokaStatus');
          print(
            '  [FAIL STAGE 2 - ASSET CDN]: None of the CDNs served a valid image file.\n',
          );
          continue;
        }

        successCount++;
        final metaFile = File(p.join(file.parent.path, 'icon.meta.json'));
        final meta = metaFile.existsSync()
            ? jsonDecode(metaFile.readAsStringSync()) as Map<String, dynamic>
            : <String, dynamic>{};

        print('Item: $name');
        print('  - canonicalItemId: $id');
        print('  - internalAssetName: ${binding.internalAssetName}');
        print('  - asset-index source: ${binding.sourceProvider}');
        print('  - Origin A (project_amber): $amberStatus');
        print('  - Origin B (enka): $enkaStatus');
        print('  - Origin C (nanoka): $nanokaStatus');
        print('  - final successful origin: ${meta['successfulOriginId']}');
        print('  - content type: ${meta['contentType']}');
        print('  - size: ${file.lengthSync()} bytes');
        print('  - disk cache path: ${file.path}\n');
      }

      print(
        '================================================================================',
      );
      print(
        'Total Items Probed: ${probeTargets.length}, Successfully Resolved: $successCount\n',
      );

      client.close();

      // All 6 current characters + 3 reference items must resolve completely
      expect(successCount, equals(probeTargets.length));
    } finally {
      try {
        tempProbeDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
