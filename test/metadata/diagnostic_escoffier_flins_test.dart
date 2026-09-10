// ignore_for_file: avoid_print
@Tags(['live-network'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:drift/native.dart';

import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/database/mappers/database_mappers.dart';
import 'package:wish_tracker/data/metadata/cache/disk_visual_asset_cache.dart';
import 'package:wish_tracker/data/metadata/index/default_asset_index.g.dart';
import 'package:wish_tracker/data/metadata/index/enka_asset_index_provider.dart';
import 'package:wish_tracker/data/metadata/models/visual_asset_type.dart';
import 'package:wish_tracker/data/metadata/origins/enka_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/origins/nanoka_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/origins/project_amber_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/resolver/visual_asset_resolver.dart';
import 'package:wish_tracker/data/metadata/visual_metadata_service.dart';
import 'package:wish_tracker/data/reference/reference_data_service.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';

void main() {
  group('PHASE 5.6.1 — Visual Coverage Diagnostic: Escoffier, Flins & DB Characters', () {
    test('Diagnose Escoffier (10000112) and Flins (10000120) across all stages', () async {
      print(
        '\n================================================================',
      );
      print('DIAGNOSTIC STAGE 1: Reference Data Service & Dictionary Lookup');
      print('================================================================');

      final refService = ReferenceDataService();
      await refService.initialize(backgroundRefresh: false);
      await refService.ensureAllSupportedDictionariesLoaded();

      // Check Escoffier
      final escoffierWish = Wish(
        id: 'test_escoffier',
        accountId: 'acc_test',
        itemName: 'Escoffier',
        itemType: WishItemType.character,
        rarity: 5,
        time: DateTime.now().toUtc(),
        bannerType: BannerType.characterEvent,
        gachaType: '301',
        pity: 1,
        source: WishSource.automatic,
        createdAt: DateTime.now().toUtc(),
      );
      final escoffierIdentity = await refService.resolveWishIdentity(
        escoffierWish,
      );
      print('Escoffier Canonical Identity:');
      print('  itemName: ${escoffierWish.itemName}');
      print('  canonicalItemId: ${escoffierIdentity.canonicalItemId}');
      print('  canonicalName: ${escoffierIdentity.canonicalName}');
      print('  resolutionSource: ${escoffierIdentity.resolutionSource}');

      // Check Flins
      final flinsWish = Wish(
        id: 'test_flins',
        accountId: 'acc_test',
        itemName: 'Flins',
        itemType: WishItemType.character,
        rarity: 5,
        time: DateTime.now().toUtc(),
        bannerType: BannerType.characterEvent,
        gachaType: '301',
        pity: 1,
        source: WishSource.automatic,
        createdAt: DateTime.now().toUtc(),
      );
      final flinsIdentity = await refService.resolveWishIdentity(flinsWish);
      print('Flins Canonical Identity:');
      print('  itemName: ${flinsWish.itemName}');
      print('  canonicalItemId: ${flinsIdentity.canonicalItemId}');
      print('  canonicalName: ${flinsIdentity.canonicalName}');
      print('  resolutionSource: ${flinsIdentity.resolutionSource}');

      print(
        '\n================================================================',
      );
      print('DIAGNOSTIC STAGE 2: GameAssetIndexProvider Lookup');
      print('================================================================');

      final indexProvider = EnkaAssetIndexProvider();
      await indexProvider.initialize();

      print('Embedded default_asset_index.g.dart checks:');
      print(
        '  kDefaultAssetIndex has 10000112: ${kDefaultAssetIndex.containsKey('10000112')} (asset: ${kDefaultAssetIndex['10000112']?.asset})',
      );
      print(
        '  kDefaultAssetIndex has 10000120: ${kDefaultAssetIndex.containsKey('10000120')} (asset: ${kDefaultAssetIndex['10000120']?.asset})',
      );

      final bindingEscoffierWithId = await indexProvider.getBinding('10000112');
      print(
        '  getBinding("10000112"): ${bindingEscoffierWithId?.internalAssetName}',
      );

      final bindingEscoffierWithNameOnly = await indexProvider.getBinding(
        'Escoffier',
        fallbackName: 'Escoffier',
      );
      print(
        '  getBinding("Escoffier", fallbackName: "Escoffier"): ${bindingEscoffierWithNameOnly?.internalAssetName}',
      );

      final bindingFlinsWithId = await indexProvider.getBinding('10000120');
      print(
        '  getBinding("10000120"): ${bindingFlinsWithId?.internalAssetName}',
      );

      final bindingFlinsWithNameOnly = await indexProvider.getBinding(
        'Flins',
        fallbackName: 'Flins',
      );
      print(
        '  getBinding("Flins", fallbackName: "Flins"): ${bindingFlinsWithNameOnly?.internalAssetName}',
      );

      print(
        '\n================================================================',
      );
      print('DIAGNOSTIC STAGE 3: Direct Remote CDN Probing');
      print('================================================================');

      final client = http.Client();
      try {
        final targets = [
          {'name': 'Escoffier', 'asset': 'UI_AvatarIcon_Escoffier'},
          {'name': 'Iansan', 'asset': 'UI_AvatarIcon_Iansan'},
          {'name': 'Varesa', 'asset': 'UI_AvatarIcon_Varesa'},
          {'name': 'Skirk', 'asset': 'UI_AvatarIcon_SkirkNew'},
          {'name': 'Ineffa', 'asset': 'UI_AvatarIcon_Ineffa'},
          {'name': 'Mavuika', 'asset': 'UI_AvatarIcon_Mavuika'},
          {'name': 'Mizuki', 'asset': 'UI_AvatarIcon_Mizuki'},
          {'name': 'Odette', 'asset': 'UI_AvatarIcon_Odette'},
          {'name': 'Columbina', 'asset': 'UI_AvatarIcon_Columbina'},
          {'name': 'Zibai', 'asset': 'UI_AvatarIcon_Zibai'},
          {'name': 'Linnea', 'asset': 'UI_AvatarIcon_Linnea'},
          {'name': 'Flins', 'asset': 'UI_AvatarIcon_Flins'},
        ];

        final origins = [
          ProjectAmberVisualAssetOrigin(),
          EnkaVisualAssetOrigin(),
          NanokaVisualAssetOrigin(),
        ];

        for (final target in targets) {
          final asset = target['asset']!;
          print('Probing asset: $asset (${target['name']})');
          for (final origin in origins) {
            final uri = origin.buildUri(
              internalAssetName: asset,
              type: VisualAssetType.icon,
            );
            try {
              final resp = await client
                  .head(uri)
                  .timeout(const Duration(seconds: 4));
              print('  [${origin.originId}] $uri -> ${resp.statusCode}');
            } catch (e) {
              print('  [${origin.originId}] $uri -> ERROR: $e');
            }
          }
        }
      } finally {
        client.close();
      }

      print(
        '\n================================================================',
      );
      print('DIAGNOSTIC STAGE 4: VisualMetadataService End-to-End Resolution');
      print('================================================================');

      final tempDir = Directory.systemTemp.createTempSync('diagnostic_visual_');
      try {
        final cache = DiskVisualAssetCache(customBaseDir: tempDir);
        final resolver = VisualAssetResolver();
        final service = VisualMetadataService(
          indexProvider: indexProvider,
          resolver: resolver,
          cache: cache,
        );

        // Test with ID
        final f1 = await service.resolveIconFile(
          canonicalItemId: '10000112',
          fallbackName: 'Escoffier',
        );
        print(
          'resolveIconFile(canonicalItemId: "10000112", fallbackName: "Escoffier") -> ${f1?.path} (exists: ${f1?.existsSync()})',
        );

        // Test with null ID
        final f2 = await service.resolveIconFile(
          canonicalItemId: null,
          fallbackName: 'Escoffier',
        );
        print(
          'resolveIconFile(canonicalItemId: null, fallbackName: "Escoffier") -> ${f2?.path} (exists: ${f2?.existsSync()})',
        );

        // Test Flins with ID
        final f3 = await service.resolveIconFile(
          canonicalItemId: '10000120',
          fallbackName: 'Flins',
        );
        print(
          'resolveIconFile(canonicalItemId: "10000120", fallbackName: "Flins") -> ${f3?.path} (exists: ${f3?.existsSync()})',
        );

        // Test Flins with null ID
        final f4 = await service.resolveIconFile(
          canonicalItemId: null,
          fallbackName: 'Flins',
        );
        print(
          'resolveIconFile(canonicalItemId: null, fallbackName: "Flins") -> ${f4?.path} (exists: ${f4?.existsSync()})',
        );
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Audit All Unique Characters in Real Production DB', () async {
      final realDbFile = await AppPaths.getDatabaseFile();
      if (!await realDbFile.exists()) {
        print(
          'Real database file not found at ${realDbFile.path}, skipping DB audit',
        );
        return;
      }

      print(
        '\n================================================================',
      );
      print('DIAGNOSTIC STAGE 5: Real Production Database Character Coverage');
      print('================================================================');

      final tempDir = Directory.systemTemp.createTempSync('db_char_audit_');
      final tempDbFile = File(p.join(tempDir.path, 'temp_audit.db'));
      await realDbFile.copy(tempDbFile.path);

      final db = AppDatabase(NativeDatabase(tempDbFile));
      try {
        final accounts = await db.accountDao.getAllAccounts();
        final allDbWishes = <Wish>[];
        for (final acc in accounts) {
          final w = await db.wishDao.getAllWishesAscending(acc.id);
          allDbWishes.addAll(w.map((e) => e.toDomain()));
        }

        final uniqueCharacters = <String, Wish>{};
        for (final wish in allDbWishes) {
          if (wish.itemType == WishItemType.character) {
            uniqueCharacters.putIfAbsent(wish.itemName, () => wish);
          }
        }

        print('Total Unique Characters in DB: ${uniqueCharacters.length}');

        final refService = ReferenceDataService();
        await refService.initialize(backgroundRefresh: false);
        await refService.ensureAllSupportedDictionariesLoaded();

        final indexProvider = EnkaAssetIndexProvider();
        await indexProvider.initialize();

        int resolvedCount = 0;
        int missingBindingCount = 0;
        final missingList = <String>[];

        for (final entry in uniqueCharacters.entries) {
          final wish = entry.value;
          final identity = await refService.resolveWishIdentity(wish);
          final canonicalId = identity.canonicalItemId ?? wish.itemId;
          final binding = canonicalId != null
              ? await indexProvider.getBinding(canonicalId)
              : null;

          if (binding != null) {
            resolvedCount++;
          } else {
            missingBindingCount++;
            missingList.add(
              '${entry.key} (canonicalId: $canonicalId, rawItemId: ${wish.itemId}, provenance: ${identity.resolutionSource.name})',
            );
          }
        }

        print('Audit Summary:');
        print('  Total unique characters: ${uniqueCharacters.length}');
        print('  Resolved asset bindings: $resolvedCount');
        print('  Missing asset bindings: $missingBindingCount');
        if (missingList.isNotEmpty) {
          print('  Missing Items:');
          for (final m in missingList) {
            print('    - $m');
          }
        }
      } finally {
        await db.close();
        tempDir.deleteSync(recursive: true);
      }
    });
  });
}
