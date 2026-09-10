// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

import 'package:wish_tracker/data/metadata/cache/disk_visual_asset_cache.dart';
import 'package:wish_tracker/data/metadata/index/enka_asset_index_provider.dart';
import 'package:wish_tracker/data/metadata/index/remote_asset_index_source.dart';
import 'package:wish_tracker/data/metadata/models/game_asset_binding.dart';
import 'package:wish_tracker/data/metadata/models/visual_asset_descriptor.dart';
import 'package:wish_tracker/data/metadata/models/visual_asset_type.dart';
import 'package:wish_tracker/data/metadata/models/visual_item_metadata.dart';
import 'package:wish_tracker/data/metadata/origins/enka_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/origins/nanoka_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/origins/project_amber_visual_asset_origin.dart';
import 'package:wish_tracker/data/metadata/resolver/visual_asset_resolver.dart';
import 'package:wish_tracker/data/metadata/visual_metadata_service.dart';
import 'package:wish_tracker/data/reference/dictionary/compact_cross_locale_index.dart';
import 'package:wish_tracker/data/reference/reference_data_service.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/pity_status.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/domain/services/pity_calculator.dart';

class MockRemoteAssetIndexSource implements RemoteAssetIndexSource {
  @override
  final String sourceId;
  final Future<Map<String, GameAssetBinding>?> Function() fetcher;

  MockRemoteAssetIndexSource({
    this.sourceId = 'mock_remote_source',
    required this.fetcher,
  });

  @override
  Future<Map<String, GameAssetBinding>?> fetchCurrentIndex() => fetcher();
}

class _LegacyLocalizedReferenceDataService extends ReferenceDataService {
  bool indexWasEnsured = false;

  @override
  Future<CompactCrossLocaleIndex?> ensureCrossLocaleIndexLoaded() async {
    indexWasEnsured = true;
    return null;
  }

  @override
  Future<ResolvedWishIdentity> resolveIdentity({
    String? rawItemId,
    required String itemName,
    String? rawLang,
  }) async {
    return ResolvedWishIdentity(
      rawItemId: rawItemId,
      canonicalItemId: '14522',
      canonicalName: "Nocturne's Curtain Call",
      resolutionSource:
          IdentityResolutionSource.uigfDictionaryCrossLocaleUnique,
      state: IdentityResolutionState.resolved,
      catalogVersion: 1,
      resolvedAt: DateTime.utc(2026, 9, 8),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('visual_metadata_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  group('Phase 5.6 Visual Metadata — Models & Invariants', () {
    test('canonicalItemId remains strictly String throughout all models', () {
      const canonicalId = '10000089';
      expect(canonicalId, isA<String>());

      final binding = GameAssetBinding(
        canonicalItemId: canonicalId,
        internalAssetName: 'UI_AvatarIcon_Furina',
        itemType: WishItemType.character,
        rarity: 5,
        sourceProvider: 'embedded_reference_mapping',
      );
      expect(binding.canonicalItemId, equals('10000089'));
      expect(binding.canonicalItemId, isA<String>());

      final desc = VisualAssetDescriptor(
        canonicalItemId: canonicalId,
        internalAssetName: 'UI_AvatarIcon_Furina',
        assetType: VisualAssetType.icon,
        originId: 'project_amber',
      );
      expect(desc.canonicalItemId, equals('10000089'));
      expect(desc.canonicalItemId, isA<String>());

      final meta = VisualItemMetadata(
        canonicalItemId: canonicalId,
        internalAssetName: 'UI_AvatarIcon_Furina',
        englishName: 'Furina',
        itemType: WishItemType.character,
        rarity: 5,
        iconAsset: desc,
      );
      expect(meta.canonicalItemId, equals('10000089'));
      expect(meta.canonicalItemId, isA<String>());
    });

    test('GameAssetBinding serializes and deserializes cleanly', () {
      final binding = GameAssetBinding(
        canonicalItemId: '10000052',
        internalAssetName: 'UI_AvatarIcon_Shougun',
        itemType: WishItemType.character,
        rarity: 5,
        sourceProvider: 'embedded_reference_mapping',
        sourceRevision: 'v1.0',
      );

      final json = binding.toJson();
      final roundTrip = GameAssetBinding.fromJson(json);

      expect(roundTrip.canonicalItemId, equals('10000052'));
      expect(roundTrip.internalAssetName, equals('UI_AvatarIcon_Shougun'));
      expect(roundTrip.itemType, equals(WishItemType.character));
      expect(roundTrip.rarity, equals(5));
      expect(roundTrip.sourceProvider, equals('embedded_reference_mapping'));
      expect(roundTrip.sourceRevision, equals('v1.0'));
    });

    test('GameAssetBinding.getAssetNameFor derives icon, splash art, and card art names', () {
      final characterBinding = GameAssetBinding(
        canonicalItemId: '10000089',
        internalAssetName: 'UI_AvatarIcon_Furina',
        itemType: WishItemType.character,
        rarity: 5,
      );

      expect(
        characterBinding.getAssetNameFor(VisualAssetType.icon),
        equals('UI_AvatarIcon_Furina'),
      );
      expect(
        characterBinding.getAssetNameFor(VisualAssetType.gachaIcon),
        equals('UI_Gacha_AvatarImg_Furina'),
      );
      expect(
        characterBinding.getAssetNameFor(VisualAssetType.card),
        equals('UI_AvatarIcon_Furina_Card'),
      );

      final weaponBinding = GameAssetBinding(
        canonicalItemId: '13501',
        internalAssetName: 'UI_EquipIcon_Pole_Homa',
        itemType: WishItemType.weapon,
        rarity: 5,
      );

      expect(
        weaponBinding.getAssetNameFor(VisualAssetType.icon),
        equals('UI_EquipIcon_Pole_Homa'),
      );
      expect(
        weaponBinding.getAssetNameFor(VisualAssetType.gachaIcon),
        equals('UI_Gacha_EquipIcon_Pole_Homa'),
      );
      expect(
        weaponBinding.getAssetNameFor(VisualAssetType.card),
        equals('UI_EquipIcon_Pole_Homa'),
      );
    });
  });

  group('Phase 5.6 EnkaAssetIndexProvider Reference Mapping & Dynamic Updates', () {
    test('Embedded reference mappings baseline maps verified characters to internal UI_* assets', () async {
      final provider = EnkaAssetIndexProvider(customCacheDir: tempDir);
      await provider.initialize();

      // Characters
      final ayaka = await provider.getBinding('10000002');
      expect(ayaka?.internalAssetName, equals('UI_AvatarIcon_Ayaka'));

      final raiden = await provider.getBinding('10000052');
      expect(raiden?.internalAssetName, equals('UI_AvatarIcon_Shougun'));

      final kazuha = await provider.getBinding('10000047');
      expect(kazuha?.internalAssetName, equals('UI_AvatarIcon_Kazuha'));

      final hutao = await provider.getBinding('10000046');
      expect(hutao?.internalAssetName, equals('UI_AvatarIcon_Hutao'));

      final jean = await provider.getBinding('10000003');
      expect(jean?.internalAssetName, equals('UI_AvatarIcon_Qin'));

      final furina = await provider.getBinding('10000089');
      expect(furina?.internalAssetName, equals('UI_AvatarIcon_Furina'));

      final varesa = await provider.getBinding('10000111');
      expect(varesa?.internalAssetName, equals('UI_AvatarIcon_Varesa'));

      final skirk = await provider.getBinding('10000114');
      expect(skirk?.internalAssetName, equals('UI_AvatarIcon_SkirkNew'));

      final columbina = await provider.getBinding('10000125');
      expect(columbina?.internalAssetName, equals('UI_AvatarIcon_Columbina'));

      final zibai = await provider.getBinding('10000126');
      expect(zibai?.internalAssetName, equals('UI_AvatarIcon_Zibai'));

      final linnea = await provider.getBinding('10000130');
      expect(linnea?.internalAssetName, equals('UI_AvatarIcon_Linnea'));

      final odette = await provider.getBinding('10000150');
      expect(odette?.internalAssetName, equals('UI_AvatarIcon_Odette'));
    });

    test('Embedded reference mappings baseline maps verified weapons to internal UI_* assets', () async {
      final provider = EnkaAssetIndexProvider(customCacheDir: tempDir);
      await provider.initialize();

      final debateClub = await provider.getBinding('12305');
      expect(
        debateClub?.internalAssetName,
        equals('UI_EquipIcon_Claymore_Reasoning'),
      );

      final tome = await provider.getBinding('14513');
      expect(tome?.internalAssetName, equals('UI_EquipIcon_Catalyst_Wheatley'));

      final homa = await provider.getBinding('13501');
      expect(homa?.internalAssetName, equals('UI_EquipIcon_Pole_Homa'));

      final ayus = await provider.getBinding('11512');
      expect(ayus?.internalAssetName, equals('UI_EquipIcon_Sword_Ayus'));
    });

    test('Unindexed candidate with fallbackName does NOT fabricate UI_* identifier', () async {
      int cdnRequestsCount = 0;
      final client = MockClient((req) async {
        cdnRequestsCount++;
        return http.Response('Not found', 404);
      });

      final indexProvider = EnkaAssetIndexProvider(customCacheDir: tempDir);
      final resolver = VisualAssetResolver(client: client);
      final cache = DiskVisualAssetCache(
        client: client,
        customBaseDir: tempDir,
      );
      final service = VisualMetadataService(
        indexProvider: indexProvider,
        resolver: resolver,
        cache: cache,
      );

      // Unknown canonical ID with display name
      final binding = await indexProvider.getBinding(
        '99999901',
        fallbackName: 'UnknownFutureCharacter',
        itemType: WishItemType.character,
      );

      // 1. Must return null binding (no fabricated UI_* name)
      expect(binding, isNull);

      // 2. High-level service resolution returns null (triggering UI procedural placeholder)
      final file = await service.resolveIconFile(
        canonicalItemId: '99999901',
        fallbackName: 'UnknownFutureCharacter',
        itemType: WishItemType.character,
      );
      expect(file, isNull);

      // 3. ZERO CDN requests issued for fabricated UI_* names
      expect(
        cdnRequestsCount,
        equals(0),
        reason:
            'Zero network requests should be issued for unverified identifiers',
      );
    });

    test('Dynamic remote refresh: unlisted synthetic ID is added, cached, and survives offline restart', () async {
      const futureId = '10000199';
      const futureAsset = 'UI_AvatarIcon_FutureHero';

      // 1. Initial provider has no futureId
      final mockRemote = MockRemoteAssetIndexSource(
        fetcher: () async => {
          futureId: const GameAssetBinding(
            canonicalItemId: futureId,
            internalAssetName: futureAsset,
            itemType: WishItemType.character,
            rarity: 5,
            sourceProvider: 'remote_update',
          ),
        },
      );

      final provider = EnkaAssetIndexProvider(
        customCacheDir: tempDir,
        remoteSource: mockRemote,
      );
      await provider.initialize();

      expect(provider.contains(futureId), isFalse);

      // 2. Perform dynamic refresh
      final refreshSuccess = await provider.refreshCurrentIndex();
      expect(refreshSuccess, isTrue);
      expect(provider.contains(futureId), isTrue);

      final resolved = await provider.getBinding(futureId);
      expect(resolved?.internalAssetName, equals(futureAsset));
      expect(resolved?.sourceProvider, equals('remote_update'));

      // 3. Restart provider offline (without remote source) -> verifies disk cache persistence
      final offlineProvider = EnkaAssetIndexProvider(
        customCacheDir: tempDir,
        remoteSource: null, // offline
      );
      await offlineProvider.initialize();

      expect(offlineProvider.contains(futureId), isTrue);
      final offlineResolved = await offlineProvider.getBinding(futureId);
      expect(offlineResolved?.internalAssetName, equals(futureAsset));
    });

    test('Dynamic remote refresh: malformed response preserves previous valid cached index', () async {
      const validId = '10000188';
      const validAsset = 'UI_AvatarIcon_ValidHero';

      // Step 1: Pre-populate cache with valid entry
      final provider1 = EnkaAssetIndexProvider(
        customCacheDir: tempDir,
        remoteSource: MockRemoteAssetIndexSource(
          fetcher: () async => {
            validId: const GameAssetBinding(
              canonicalItemId: validId,
              internalAssetName: validAsset,
              itemType: WishItemType.character,
              rarity: 5,
            ),
          },
        ),
      );
      await provider1.initialize();
      await provider1.refreshCurrentIndex();
      expect(provider1.contains(validId), isTrue);

      // Step 2: Next refresh fails with malformed/error response
      final provider2 = EnkaAssetIndexProvider(
        customCacheDir: tempDir,
        remoteSource: MockRemoteAssetIndexSource(
          fetcher: () async =>
              throw const FormatException('Corrupt JSON from server'),
        ),
      );
      await provider2.initialize();
      final failedRefresh = await provider2.refreshCurrentIndex();
      expect(failedRefresh, isFalse);

      // Previous valid cached index and embedded baseline MUST survive
      expect(provider2.contains(validId), isTrue);
      expect(
        provider2.contains('10000002'),
        isTrue,
      ); // Ayaka from embedded baseline
      final check = await provider2.getBinding(validId);
      expect(check?.internalAssetName, equals(validAsset));
    });

    test('Dynamic remote refresh: remote snapshot omission NEVER deletes embedded or cached mappings', () async {
      // Remote source only provides one single item (omitting all 400+ embedded items)
      const newItemId = '10000177';
      final provider = EnkaAssetIndexProvider(
        customCacheDir: tempDir,
        remoteSource: MockRemoteAssetIndexSource(
          fetcher: () async => {
            newItemId: const GameAssetBinding(
              canonicalItemId: newItemId,
              internalAssetName: 'UI_AvatarIcon_SparseNew',
              itemType: WishItemType.character,
              rarity: 5,
            ),
          },
        ),
      );
      await provider.initialize();
      await provider.refreshCurrentIndex();

      // Additive merge invariant: both the new item AND old items must exist
      expect(provider.contains(newItemId), isTrue);
      expect(provider.contains('10000002'), isTrue); // Ayaka
      expect(provider.contains('10000089'), isTrue); // Furina
      expect(provider.contains('10000111'), isTrue); // Varesa
      expect(provider.contains('12305'), isTrue); // Debate Club
    });
  });

  group('Phase 5.6 VisualAssetOrigin Implementations', () {
    test('NanokaVisualAssetOrigin formats correct WebP URI', () {
      const origin = NanokaVisualAssetOrigin();
      expect(origin.originId, equals('nanoka'));

      final uri = origin.buildUri(
        internalAssetName: 'UI_AvatarIcon_Furina',
        type: VisualAssetType.icon,
      );
      expect(
        uri.toString(),
        equals('https://static.nanoka.cc/gi/UI/UI_AvatarIcon_Furina.webp'),
      );
    });

    test('ProjectAmberVisualAssetOrigin formats correct PNG URI', () {
      const origin = ProjectAmberVisualAssetOrigin();
      expect(origin.originId, equals('project_amber'));

      final uri = origin.buildUri(
        internalAssetName: 'UI_AvatarIcon_Furina',
        type: VisualAssetType.icon,
      );
      expect(
        uri.toString(),
        equals('https://gi.yatta.moe/assets/UI/UI_AvatarIcon_Furina.png'),
      );
    });

    test('EnkaVisualAssetOrigin formats correct PNG URI', () {
      const origin = EnkaVisualAssetOrigin();
      expect(origin.originId, equals('enka'));

      final uri = origin.buildUri(
        internalAssetName: 'UI_AvatarIcon_Furina',
        type: VisualAssetType.icon,
      );
      expect(
        uri.toString(),
        equals('https://enka.network/ui/UI_AvatarIcon_Furina.png'),
      );
    });
  });

  group('Phase 5.6 VisualAssetResolver Failover & Negative Cache', () {
    test('Default origin priority is 1. Project Amber, 2. Enka, 3. Nanoka', () {
      final resolver = VisualAssetResolver();
      final ids = resolver.origins.map((o) => o.originId).toList();
      expect(ids, equals(['project_amber', 'enka', 'nanoka']));
    });

    test('Resolver successfully falls over from failing Origin 1 (Project Amber) to Origin 2 (Enka)', () async {
      final fakePngBytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        1,
        2,
        3,
        4,
      ]);
      final requestedUrls = <String>[];

      final client = MockClient((req) async {
        requestedUrls.add(req.url.toString());
        if (req.url.host == 'gi.yatta.moe') {
          // Origin 1 fails with 404
          return http.Response('Not found', 404);
        }
        if (req.url.host == 'enka.network') {
          // Origin 2 succeeds
          return http.Response.bytes(
            fakePngBytes,
            200,
            headers: {'content-type': 'image/png'},
          );
        }
        return http.Response('Unexpected', 500);
      });

      final resolver = VisualAssetResolver(
        client: client,
        origins: [
          const ProjectAmberVisualAssetOrigin(),
          const EnkaVisualAssetOrigin(),
          const NanokaVisualAssetOrigin(),
        ],
      );

      final result = await resolver.fetchAsset(
        internalAssetName: 'UI_AvatarIcon_Odette',
        type: VisualAssetType.icon,
      );

      expect(result, isNotNull);
      expect(result!.originId, equals('enka'));
      expect(result.bytes, equals(fakePngBytes));
      expect(
        requestedUrls,
        equals([
          'https://gi.yatta.moe/assets/UI/UI_AvatarIcon_Odette.png',
          'https://enka.network/ui/UI_AvatarIcon_Odette.png',
        ]),
      );

      // Verify Origin 1 is now in negative cache, Origin 2 is NOT
      expect(
        resolver.isOriginNegativelyCached(
          'project_amber',
          'UI_AvatarIcon_Odette',
          VisualAssetType.icon,
        ),
        isTrue,
      );
      expect(
        resolver.isOriginNegativelyCached(
          'enka',
          'UI_AvatarIcon_Odette',
          VisualAssetType.icon,
        ),
        isFalse,
      );

      // Subsequent call skips Origin 1 and goes directly to Origin 2
      requestedUrls.clear();
      final secondResult = await resolver.fetchAsset(
        internalAssetName: 'UI_AvatarIcon_Odette',
        type: VisualAssetType.icon,
      );
      expect(secondResult?.originId, equals('enka'));
      expect(
        requestedUrls,
        equals(['https://enka.network/ui/UI_AvatarIcon_Odette.png']),
        reason: 'Negatively cached origin must be bypassed without issuing HTTP request',
      );
    });

    test(
      'Resolver falls through to Origin 3 when Origins 1 & 2 fail',
      () async {
        final fakeWebpBytes = Uint8List.fromList([
          0x52,
          0x49,
          0x46,
          0x46,
          0,
          0,
          0,
          0,
          0x57,
          0x45,
          0x42,
          0x50,
        ]);

        final client = MockClient((req) async {
          if (req.url.host == 'gi.yatta.moe') {
            return http.Response('Not found', 404);
          }
          if (req.url.host == 'enka.network') {
            return http.Response('Not found', 404);
          }
          if (req.url.host == 'static.nanoka.cc') {
            return http.Response.bytes(
              fakeWebpBytes,
              200,
              headers: {'content-type': 'image/webp'},
            );
          }
          return http.Response('Error', 500);
        });

        final resolver = VisualAssetResolver(
          client: client,
          origins: [
            const ProjectAmberVisualAssetOrigin(),
            const EnkaVisualAssetOrigin(),
            const NanokaVisualAssetOrigin(),
          ],
        );

        final result = await resolver.fetchAsset(
          internalAssetName: 'UI_AvatarIcon_Columbina',
          type: VisualAssetType.icon,
        );

        expect(result, isNotNull);
        expect(result!.originId, equals('nanoka'));
        expect(
          resolver.isOriginNegativelyCached(
            'project_amber',
            'UI_AvatarIcon_Columbina',
            VisualAssetType.icon,
          ),
          isTrue,
        );
        expect(
          resolver.isOriginNegativelyCached(
            'enka',
            'UI_AvatarIcon_Columbina',
            VisualAssetType.icon,
          ),
          isTrue,
        );
        expect(
          resolver.isOriginNegativelyCached(
            'nanoka',
            'UI_AvatarIcon_Columbina',
            VisualAssetType.icon,
          ),
          isFalse,
        );
      },
    );

    test('Resolver returns null when all origins fail', () async {
      final client = MockClient(
        (req) async => http.Response('404 Not Found', 404),
      );

      final resolver = VisualAssetResolver(
        client: client,
        origins: [
          const ProjectAmberVisualAssetOrigin(),
          const EnkaVisualAssetOrigin(),
          const NanokaVisualAssetOrigin(),
        ],
      );

      final result = await resolver.fetchAsset(
        internalAssetName: 'UI_AvatarIcon_NonExistent',
        type: VisualAssetType.icon,
      );

      expect(result, isNull);
      expect(
        resolver.isOriginNegativelyCached(
          'project_amber',
          'UI_AvatarIcon_NonExistent',
          VisualAssetType.icon,
        ),
        isTrue,
      );
      expect(
        resolver.isOriginNegativelyCached(
          'enka',
          'UI_AvatarIcon_NonExistent',
          VisualAssetType.icon,
        ),
        isTrue,
      );
      expect(
        resolver.isOriginNegativelyCached(
          'nanoka',
          'UI_AvatarIcon_NonExistent',
          VisualAssetType.icon,
        ),
        isTrue,
      );
    });
  });

  group('Phase 5.6 DiskVisualAssetCache Operations & Canonical Storage', () {
    test('Valid asset stored under provider-independent canonical ID path with companion metadata', () async {
      final fakePngBytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        1,
        2,
        3,
        4,
      ]);

      final cache = DiskVisualAssetCache(customBaseDir: tempDir);

      final savedFile = await cache.storeAsset(
        canonicalItemId: '10000089',
        internalAssetName: 'UI_AvatarIcon_Furina',
        type: VisualAssetType.icon,
        bytes: fakePngBytes,
        contentType: 'image/png',
        originId: 'project_amber',
        remoteUri: Uri.parse(
          'https://gi.yatta.moe/assets/UI/UI_AvatarIcon_Furina.png',
        ),
        itemType: WishItemType.character,
      );

      expect(savedFile, isNotNull);
      expect(savedFile!.existsSync(), isTrue);
      // Path must be provider-independent: characters/10000089/icon.png
      expect(
        p.normalize(savedFile.path),
        contains(p.normalize('characters/10000089/icon.png')),
      );

      // Check companion metadata file
      final metaFile = File(p.join(savedFile.parent.path, 'icon.meta.json'));
      expect(metaFile.existsSync(), isTrue);

      final metaJson =
          jsonDecode(metaFile.readAsStringSync()) as Map<String, dynamic>;
      expect(metaJson['canonicalItemId'], equals('10000089'));
      expect(metaJson['internalAssetName'], equals('UI_AvatarIcon_Furina'));
      expect(metaJson['successfulOriginId'], equals('project_amber'));
      expect(
        metaJson['sourceUrl'],
        equals('https://gi.yatta.moe/assets/UI/UI_AvatarIcon_Furina.png'),
      );
      expect(metaJson['contentType'], equals('image/png'));
      expect(metaJson['sha256'], isNotEmpty);
      expect(metaJson['sizeBytes'], equals(fakePngBytes.length));
    });

    test('Offline cache hit returns file without contacting network', () async {
      // Pre-seed local cache file
      final targetDir = Directory(
        p.join(tempDir.path, 'characters', '10000089'),
      );
      targetDir.createSync(recursive: true);
      final seededFile = File(p.join(targetDir.path, 'icon.png'));
      seededFile.writeAsBytesSync([1, 2, 3, 4], flush: true);

      final client = MockClient((req) async {
        fail('Network should never be contacted on offline hit');
      });

      final cache = DiskVisualAssetCache(
        client: client,
        customBaseDir: tempDir,
      );

      final result = await cache.getCachedFile(
        canonicalItemId: '10000089',
        type: VisualAssetType.icon,
        itemType: WishItemType.character,
      );

      expect(result, isNotNull);
      expect(p.normalize(result!.path), equals(p.normalize(seededFile.path)));
    });

    test('Corrupted 0-byte cache file is purged upon detection', () async {
      final targetDir = Directory(
        p.join(tempDir.path, 'characters', '10000089'),
      );
      targetDir.createSync(recursive: true);
      final corruptFile = File(p.join(targetDir.path, 'icon.png'));
      corruptFile.writeAsBytesSync([], flush: true); // 0 bytes

      final cache = DiskVisualAssetCache(customBaseDir: tempDir);

      final result = await cache.getCachedFile(
        canonicalItemId: '10000089',
        type: VisualAssetType.icon,
        itemType: WishItemType.character,
      );

      expect(result, isNull);
      expect(
        corruptFile.existsSync(),
        isFalse,
        reason: 'Zero-byte corrupt file must be deleted',
      );
    });

    test(
      'Non-image and oversized payloads are rejected from disk cache',
      () async {
        final cache = DiskVisualAssetCache(customBaseDir: tempDir);

        // Non-image text/html
        final htmlBytes = utf8.encode(
          '<html><body>404 Not Found</body></html>',
        );
        final htmlSaved = await cache.storeAsset(
          canonicalItemId: '10000001',
          internalAssetName: 'UI_AvatarIcon_Fake',
          type: VisualAssetType.icon,
          bytes: htmlBytes,
          contentType: 'text/html',
          originId: 'test',
          remoteUri: Uri.parse('http://example.com/icon.png'),
        );
        expect(htmlSaved, isNull);

        // Oversized (>5MB)
        final bigBytes = Uint8List(6 * 1024 * 1024);
        final bigSaved = await cache.storeAsset(
          canonicalItemId: '10000002',
          internalAssetName: 'UI_AvatarIcon_Big',
          type: VisualAssetType.icon,
          bytes: bigBytes,
          contentType: 'image/png',
          originId: 'test',
          remoteUri: Uri.parse('http://example.com/icon.png'),
        );
        expect(bigSaved, isNull);
      },
    );
  });

  group('Phase 5.6 VisualMetadataService End-to-End Integration', () {
    test('End-to-end resolution coordinates index, failover resolver, and disk cache', () async {
      final fakePngBytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        10,
        20,
        30,
      ]);

      final client = MockClient((req) async {
        if (req.url.host == 'gi.yatta.moe') {
          return http.Response.bytes(
            fakePngBytes,
            200,
            headers: {'content-type': 'image/png'},
          );
        }
        return http.Response('Error', 500);
      });

      final indexProvider = EnkaAssetIndexProvider(customCacheDir: tempDir);
      final resolver = VisualAssetResolver(client: client);
      final cache = DiskVisualAssetCache(
        client: client,
        customBaseDir: tempDir,
      );

      final service = VisualMetadataService(
        indexProvider: indexProvider,
        resolver: resolver,
        cache: cache,
      );

      final file = await service.resolveIconFile(
        canonicalItemId: '10000089', // Furina
        fallbackName: 'Furina',
        itemType: WishItemType.character,
        rarity: 5,
      );

      expect(file, isNotNull);
      expect(file!.existsSync(), isTrue);
      expect(file.lengthSync(), equals(fakePngBytes.length));

      // Check offline path on second call: zero network calls
      final cachedFile = await service.resolveIconFile(
        canonicalItemId: '10000089',
        itemType: WishItemType.character,
      );
      expect(cachedFile, isNotNull);
      expect(p.normalize(cachedFile!.path), equals(p.normalize(file.path)));

      // Check Splash Art resolution (UI_Gacha_AvatarImg_Furina -> gachaIcon.png)
      final splashFile = await service.resolveSplashFile(
        canonicalItemId: '10000089',
        itemType: WishItemType.character,
      );
      expect(splashFile, isNotNull);
      expect(splashFile!.existsSync(), isTrue);
      expect(p.basename(splashFile.path), equals('gachaIcon.png'));

      // Check Card Art resolution (UI_AvatarIcon_Furina_Card -> card.png)
      final cardFile = await service.resolveCardFile(
        canonicalItemId: '10000089',
        itemType: WishItemType.character,
      );
      expect(cardFile, isNotNull);
      expect(cardFile!.existsSync(), isTrue);
      expect(p.basename(cardFile.path), equals('card.png'));
    });
  });

  group('Localized legacy wish artwork resolution', () {
    test(
      'resolves Nocturno tras el Velo before downloading its cached splash',
      () async {
        final referenceData = _LegacyLocalizedReferenceDataService();
        Uri? requestedUri;
        final fakePngBytes = Uint8List.fromList([
          0x89,
          0x50,
          0x4e,
          0x47,
          0x0d,
          0x0a,
          0x1a,
          0x0a,
        ]);
        final client = MockClient((request) async {
          requestedUri = request.url;
          return http.Response.bytes(
            fakePngBytes,
            200,
            headers: {'content-type': 'image/png'},
          );
        });
        final service = VisualMetadataService(
          referenceDataService: referenceData,
          indexProvider: EnkaAssetIndexProvider(customCacheDir: tempDir),
          resolver: VisualAssetResolver(client: client),
          cache: DiskVisualAssetCache(client: client, customBaseDir: tempDir),
        );

        final file = await service.resolveSplashFile(
          fallbackName: 'Nocturno tras el Velo',
          itemType: WishItemType.weapon,
          rarity: 5,
        );

        expect(referenceData.indexWasEnsured, isTrue);
        expect(file, isNotNull);
        expect(p.basename(file!.path), 'gachaIcon.png');
        expect(
          requestedUri?.path,
          contains('UI_Gacha_EquipIcon_Catalyst_Brisingamen.png'),
        );
      },
    );
  });

  group('Phase 5.6 Domain & Calculation Isolation Test', () {
    test('Image network failure or missing asset has ZERO effect on pity or guarantee math', () {
      final wishes = [
        Wish(
          id: 'w1',
          accountId: 'acc1',
          time: DateTime(2026, 1, 1),
          itemName: 'Debate Club',
          itemType: WishItemType.weapon,
          rarity: 3,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 1,
          createdAt: DateTime(2026, 1, 1),
        ),
        Wish(
          id: 'w2',
          accountId: 'acc1',
          time: DateTime(2026, 1, 2),
          itemName: 'Keqing',
          itemType: WishItemType.character,
          rarity: 5,
          gachaType: '301',
          bannerType: BannerType.characterEvent,
          source: WishSource.automatic,
          pity: 2,
          createdAt: DateTime(2026, 1, 2),
        ),
      ];

      final calc = PityCalculator();
      final pityResult = calc.calculatePityChain(
        wishesChronologicalAscending: wishes,
        bannerType: BannerType.characterEvent,
      );

      expect(pityResult.currentPity, equals(0));
      expect(pityResult.currentGuarantee, equals(GuaranteeState.guaranteed));

      // Even if visual metadata service fails completely
      final service = VisualMetadataService(
        indexProvider: EnkaAssetIndexProvider(customCacheDir: tempDir),
        resolver: VisualAssetResolver(
          client: MockClient((_) async => http.Response('Server Down', 500)),
        ),
        cache: DiskVisualAssetCache(
          client: MockClient((_) async => http.Response('Server Down', 500)),
          customBaseDir: tempDir,
        ),
      );

      expect(
        service.resolveIconFile(canonicalItemId: '10000042'),
        completion(isNull),
      );
      // Pity results remain 100% identical and unaffected
      expect(pityResult.currentPity, equals(0));
      expect(pityResult.currentGuarantee, equals(GuaranteeState.guaranteed));
    });

    test(
      'Zero user/account/wish information leaked in outbound HTTP requests',
      () async {
        final outboundRequests = <http.Request>[];
        final client = MockClient((req) async {
          outboundRequests.add(req);
          return http.Response.bytes(
            Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3]),
            200,
            headers: {'content-type': 'image/png'},
          );
        });

        final resolver = VisualAssetResolver(client: client);
        final cache = DiskVisualAssetCache(
          client: client,
          customBaseDir: tempDir,
        );
        final service = VisualMetadataService(resolver: resolver, cache: cache);

        await service.resolveIconFile(
          canonicalItemId: '10000089',
          fallbackName: 'Furina',
          itemType: WishItemType.character,
        );

        for (final req in outboundRequests) {
          final fullUri = req.url.toString().toLowerCase();
          expect(fullUri, isNot(contains('uid')));
          expect(fullUri, isNot(contains('account')));
          expect(fullUri, isNot(contains('pity')));
          expect(fullUri, isNot(contains('wish')));
          expect(fullUri, isNot(contains('guarantee')));
          expect(req.headers.containsKey('Authorization'), isFalse);
          expect(req.headers.containsKey('Cookie'), isFalse);
        }
      },
    );
  });
}
