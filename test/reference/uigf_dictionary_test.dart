import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/reference/dictionary/canonical_identity_resolver.dart';
import 'package:wish_tracker/data/reference/dictionary/compact_cross_locale_index.dart';
import 'package:wish_tracker/data/reference/dictionary/reference_cache.dart';
import 'package:wish_tracker/data/reference/dictionary/uigf_dictionary.dart';
import 'package:wish_tracker/data/reference/dictionary/uigf_dictionary_locale_mapper.dart';
import 'package:wish_tracker/domain/models/banner_type.dart';
import 'package:wish_tracker/domain/models/wish.dart';

void main() {
  group('UigfDictionaryLocaleMapper', () {
    test('correctly maps 13 supported UIGF dictionary locales', () {
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('es'), 'es');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('es-es'), 'es');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('en'), 'en');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('en-us'), 'en');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('chs'), 'chs');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('zh-cn'), 'chs');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('cht'), 'cht');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('zh-tw'), 'cht');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('de'), 'de');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('fr'), 'fr');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('id'), 'id');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('ja'), 'jp');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('jp'), 'jp');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('ko'), 'kr');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('kr'), 'kr');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('pt'), 'pt');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('ru'), 'ru');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('th'), 'th');
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('vi'), 'vi');
    });

    test('strictly returns null for unsupported locales without fallback', () {
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('it-it'), isNull);
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('it'), isNull);
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('tr-tr'), isNull);
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('tr'), isNull);
      expect(UigfDictionaryLocaleMapper.toDictionaryLang('unknown'), isNull);
      expect(UigfDictionaryLocaleMapper.toDictionaryLang(''), isNull);
      expect(UigfDictionaryLocaleMapper.toDictionaryLang(null), isNull);
    });
  });

  group('UigfDictionary Core & Lookups', () {
    late UigfDictionary esDict;

    setUp(() {
      final jsonMap = {
        'Garrote del Debate': 12305,
        'Hoja Fría': 11301,
        'Sacarosa': 10000043,
        'Fischl': 10000031,
        'Neuvillette': 10000087,
        'Linnéa': '10000130', // tests string digit acceptance
      };
      esDict = UigfDictionary.fromJson('es', jsonMap, sha256: 'dummyhash');
    });

    test(
      'normalizes both numeric and string values into canonical String IDs',
      () {
        expect(esDict.lookup('Garrote del Debate'), '12305');
        expect(esDict.lookup('Linnéa'), '10000130');
      },
    );

    test('handles exact match, Unicode NFC normalization, and trimmed match', () {
      // Exact match
      expect(esDict.lookup('Hoja Fría'), '11301');

      // Unicode decomposed vs precomposed (NFC)
      // 'i' + combining acute accent (\u0069\u0301) vs precomposed 'í' (\u00ED)
      final decomposed = 'Hoja Fri\u0301a';
      expect(esDict.lookup(decomposed), '11301');

      // Trimmed match
      expect(esDict.lookup('   Sacarosa   '), '10000043');
    });

    test('returns not found for unknown item', () {
      final result = esDict.lookupDetailed('Espada Inexistente');
      expect(result, isA<NotFoundLookupResult>());
      expect(esDict.lookup('Espada Inexistente'), isNull);
    });

    test('detects ambiguous collision if multiple conflicting IDs map to same normalized key', () {
      final collisionDict = UigfDictionary.fromJson('es', {
        'Item Duplicado': 11111,
        '  item duplicado  ': 22222,
      });
      final res = collisionDict.lookupDetailed('Item Duplicado');
      expect(res, isA<AmbiguousLookupResult>());
      expect(collisionDict.lookup('Item Duplicado'), isNull);
    });
  });

  group('CanonicalIdentityResolver Precedence Rules', () {
    late CanonicalIdentityResolver resolver;
    late UigfDictionary esDict;

    setUp(() {
      resolver = CanonicalIdentityResolver();
      esDict = UigfDictionary.fromJson('es', {
        'Garrote del Debate': 12305,
        'Sacarosa': 10000043,
        'Fischl': 10000031,
        'Mona': 10000041,
        'Conflicting Sword': 99999,
      });
    });

    test(
      'Rule 1: RAW API ID ALWAYS WINS even if dictionary has a different ID',
      () async {
        // Raw API ID = 88888, dictionary says 99999
        final identity = await resolver.resolve(
          rawItemId: '88888',
          itemName: 'Conflicting Sword',
          rawLang: 'es',
          dictionary: esDict,
        );

        expect(identity.canonicalItemId, '88888');
        expect(identity.rawItemId, '88888');
        expect(identity.resolutionSource, IdentityResolutionSource.api);
        expect(identity.state, IdentityResolutionState.resolved);

        // Must record ReferenceDataConflict
        expect(resolver.recordedConflicts, hasLength(1));
        expect(resolver.recordedConflicts.first.rawItemId, '88888');
        expect(resolver.recordedConflicts.first.dictionaryItemId, '99999');
      },
    );

    test(
      'Rule 1b: Raw API ID is canonical even when absent from dictionary',
      () async {
        final identity = await resolver.resolve(
          rawItemId: '10000999',
          itemName: 'New Unreleased Hero',
          rawLang: 'es',
          dictionary: esDict,
        );

        expect(identity.canonicalItemId, '10000999');
        expect(identity.resolutionSource, IdentityResolutionSource.api);
        expect(identity.state, IdentityResolutionState.resolved);
        expect(resolver.recordedConflicts, isEmpty);
      },
    );

    test(
      'Rule 2: Unsupported locale returns unsupportedLocale without fallback',
      () async {
        final identity = await resolver.resolve(
          rawItemId: null,
          itemName: 'Garrote del Debate',
          rawLang: 'it-it', // Italian (unsupported by UIGF API)
          dictionary: esDict,
        );

        expect(identity.canonicalItemId, isNull);
        expect(identity.state, IdentityResolutionState.unsupportedLocale);
        expect(identity.resolutionSource, IdentityResolutionSource.unknown);
      },
    );

    test('Rule 3: Exact dictionary match for supported locale resolves canonical ID', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Sacarosa',
        rawLang: 'es',
        dictionary: esDict,
      );

      expect(identity.canonicalItemId, '10000043');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.uigfDictionary,
      );
      expect(identity.state, IdentityResolutionState.resolved);
    });

    test('Rule 4: Historical Catalog Fallback resolves when dictionary lacks entry', () async {
      // 'Jean' is in BannerCatalog historical standard pool but not in our tiny test esDict
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Jean',
        rawLang: 'en',
        dictionary: esDict,
      );

      expect(identity.canonicalItemId, '10000003');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.catalogNameFallback,
      );
      expect(identity.state, IdentityResolutionState.resolved);
    });

    test('Rule 5: Unknown item returns unresolved', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Objeto Totalmente Ficticio',
        rawLang: 'es',
        dictionary: esDict,
      );

      expect(identity.canonicalItemId, isNull);
      expect(identity.state, IdentityResolutionState.unresolved);
      expect(identity.resolutionSource, IdentityResolutionSource.unknown);
    });
  });

  group('ReferenceCache Persistence & Checksum Validation', () {
    late Directory tempDir;
    late ReferenceCache cache;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('wish_tracker_ref_test_');
      cache = ReferenceCache(cacheDir: tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('atomically saves and validates SHA-256 integrity on load', () async {
      final content = utf8.encode('{"Sacarosa": 10000043}');
      final sha = ReferenceCache.computeSha256(content);
      final manifest = ReferenceManifest(
        sourceUrl: 'https://api.uigf.org/dict/genshin/es.json',
        fetchedAt: DateTime.now().toUtc(),
        sha256: sha,
        recordCount: 1,
      );

      await cache.saveAtomically(
        lang: 'es',
        bytes: content,
        manifest: manifest,
      );

      // Verify file exists
      final loaded = await cache.loadValidCachedData('es');
      expect(loaded, isNotNull);
      expect(loaded!.manifest.sha256, sha);
      expect(loaded.jsonString, '{"Sacarosa": 10000043}');
    });

    test(
      'rejects corrupted cached file whose SHA-256 does not match manifest',
      () async {
        final content = utf8.encode('{"Sacarosa": 10000043}');
        final sha = ReferenceCache.computeSha256(content);
        final manifest = ReferenceManifest(
          sourceUrl: 'https://api.uigf.org/dict/genshin/es.json',
          fetchedAt: DateTime.now().toUtc(),
          sha256: sha,
          recordCount: 1,
        );

        await cache.saveAtomically(
          lang: 'es',
          bytes: content,
          manifest: manifest,
        );

        // Tamper with the cached file
        final file = File('${tempDir.path}\\es.json');
        await file.writeAsString('{"Tampered": 99999}');

        // Load should detect checksum mismatch and return null
        final loaded = await cache.loadValidCachedData('es');
        expect(loaded, isNull);
      },
    );

    test('listCachedLangs correctly lists language codes and excludes manifests and temps', () async {
      final f1 = File('${tempDir.path}\\es.json');
      await f1.writeAsString('{}');
      final f2 = File('${tempDir.path}\\en.json');
      await f2.writeAsString('{}');
      final f3 = File('${tempDir.path}\\manifest_es.json');
      await f3.writeAsString('{}');
      final f4 = File('${tempDir.path}\\fr.json.tmp');
      await f4.writeAsString('{}');
      final f5 = File('${tempDir.path}\\notes.txt');
      await f5.writeAsString('{}');

      final langs = await cache.listCachedLangs();
      expect(langs.toSet(), {'es', 'en'});
    });
  });

  group('Source-Provenance & Cross-Locale Unique Resolution', () {
    late CanonicalIdentityResolver resolver;
    late UigfDictionary esDict;
    late UigfDictionary enDict;
    late UigfDictionary jpDict;

    setUp(() {
      resolver = CanonicalIdentityResolver();
      esDict = UigfDictionary.fromJson('es', {
        'Garrote del Debate': 12305,
        'Sacarosa': 10000043,
        'Fischl': 10000031,
        'Homónimo': 11111,
      });
      enDict = UigfDictionary.fromJson('en', {
        'Debate Club': 12305,
        'Sucrose': 10000043,
        'Fischl': 10000031,
        'Homónimo': 22222,
      });
      jpDict = UigfDictionary.fromJson('jp', {
        'フィッシュル': 10000031,
        'スクロース': 10000043,
      });
    });

    final fixtureCoverage3 = CrossLocaleCoverage(
      loadedLocales: ['es', 'en', 'jp'],
      requiredLocales: ['es', 'en', 'jp'],
    );
    final fixtureCoverage2 = CrossLocaleCoverage(
      loadedLocales: ['es', 'en'],
      requiredLocales: ['es', 'en'],
    );

    test('Legacy wish with rawLang == null and unique cross-locale match resolves to uigfDictionaryCrossLocaleUnique', () async {
      final wish = Wish(
        id: 'w1',
        accountId: 'acc1',
        time: DateTime.utc(2024, 1, 1),
        itemName: 'Garrote del Debate',
        itemType: WishItemType.weapon,
        rarity: 3,
        gachaType: '301',
        bannerType: BannerType.characterEvent,
        pity: 1,
        source: WishSource.uigf,
        rawLang: null, // Legacy row: source language was never recorded
        createdAt: DateTime.utc(2024, 1, 1),
      );

      final identity = await resolver.resolveWish(
        wish,
        crossLocaleDictionaries: [esDict, enDict, jpDict],
        crossLocaleCoverage: fixtureCoverage3,
      );

      expect(identity.canonicalItemId, '12305');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.uigfDictionaryCrossLocaleUnique,
      );
      expect(identity.state, IdentityResolutionState.resolved);
      expect(identity.dictionarySource, 'uigf-dict-cross:es');
      // Crucial: wish itself is not modified and rawLang remains null
      expect(wish.rawLang, isNull);
    });

    test('Same item name across multiple dictionaries with identical canonical ID resolves to uigfDictionaryCrossLocaleUnique', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Fischl',
        rawLang: null,
        crossLocaleDictionaries: [esDict, enDict],
        crossLocaleCoverage: fixtureCoverage2,
      );

      expect(identity.canonicalItemId, '10000031');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.uigfDictionaryCrossLocaleUnique,
      );
      expect(identity.state, IdentityResolutionState.resolved);
      expect(identity.dictionarySource, contains('es'));
      expect(identity.dictionarySource, contains('en'));
    });

    test('Same item name across multiple dictionaries with CONFLICTING canonical IDs resolves to ambiguous', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Homónimo',
        rawLang: null,
        crossLocaleDictionaries: [esDict, enDict],
        crossLocaleCoverage: fixtureCoverage2,
      );

      expect(identity.canonicalItemId, isNull);
      expect(identity.resolutionSource, IdentityResolutionSource.unknown);
      expect(identity.state, IdentityResolutionState.ambiguous);
    });

    test('Future live import with rawLang "es-es" derives provider locale "es" and provenance uigfDictionary', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Sacarosa',
        rawLang: 'es-es',
        dictionary: esDict,
      );

      expect(identity.canonicalItemId, '10000043');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.uigfDictionary,
      );
      expect(identity.state, IdentityResolutionState.resolved);
      expect(identity.dictionarySource, 'uigf-dict:es');
    });

    test('Future UIGF import with rawLang "ja-jp" derives provider locale "jp" and provenance uigfDictionary', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'フィッシュル',
        rawLang: 'ja-jp',
        dictionary: jpDict,
      );

      expect(identity.canonicalItemId, '10000031');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.uigfDictionary,
      );
      expect(identity.state, IdentityResolutionState.resolved);
      expect(identity.dictionarySource, 'uigf-dict:jp');
    });

    test('Spanish-only unique name with null rawLang resolves to uigfDictionaryCrossLocaleUnique without fabricating language', () async {
      final identity = await resolver.resolve(
        rawItemId: null,
        itemName: 'Garrote del Debate',
        rawLang: null,
        crossLocaleDictionaries: [esDict, enDict, jpDict],
        crossLocaleCoverage: fixtureCoverage3,
      );

      expect(identity.canonicalItemId, '12305');
      expect(
        identity.resolutionSource,
        IdentityResolutionSource.uigfDictionaryCrossLocaleUnique,
      );
      expect(identity.state, IdentityResolutionState.resolved);
      // No language was guessed or persisted to rawLang
    });

    test('When reference coverage is INCOMPLETE, never claims crossLocaleUnique: falls back to catalog or incompleteReferenceCoverage', () async {
      // Incomplete coverage: only 3 of 13 loaded
      final incompleteCoverage = CrossLocaleCoverage(
        loadedLocales: ['es', 'en', 'jp'],
        // requiredLocales defaults to all 13 supported UIGF locales
      );
      expect(incompleteCoverage.isComplete, isFalse);

      // Case A: Item in Historical Catalog (e.g. 'Jean') -> falls back to catalogNameFallback
      final identityCatalog = await resolver.resolve(
        rawItemId: null,
        itemName: 'Jean',
        rawLang: null,
        crossLocaleDictionaries: [esDict, enDict, jpDict],
        crossLocaleCoverage: incompleteCoverage,
      );
      expect(identityCatalog.canonicalItemId, '10000003');
      expect(
        identityCatalog.resolutionSource,
        IdentityResolutionSource.catalogNameFallback,
      );
      expect(identityCatalog.state, IdentityResolutionState.resolved);

      // Case B: Item NOT in Historical Catalog -> returns incompleteReferenceCoverage
      final identityUnresolved = await resolver.resolve(
        rawItemId: null,
        itemName: 'Garrote del Debate Inexistente',
        rawLang: null,
        crossLocaleDictionaries: [esDict, enDict, jpDict],
        crossLocaleCoverage: incompleteCoverage,
      );
      expect(identityUnresolved.canonicalItemId, isNull);
      expect(
        identityUnresolved.resolutionSource,
        IdentityResolutionSource.unknown,
      );
      expect(
        identityUnresolved.state,
        IdentityResolutionState.incompleteReferenceCoverage,
      );
    });
  });

  group('CompactCrossLocaleIndex Global Indexing & Cache Persistence', () {
    late Directory tempDir;
    late ReferenceCache cache;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('compact_index_test_');
      cache = ReferenceCache(cacheDir: tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'builds, serializes to JSON, deserializes, and loads from ReferenceCache',
      () async {
        final dict1 = UigfDictionary.fromJson('es', {
          'Garrote del Debate': 12305,
          'Fischl': 10000031,
        }, sha256: 'hash_es');
        final dict2 = UigfDictionary.fromJson('en', {
          'Debate Club': 12305,
          'Fischl': 10000031,
        }, sha256: 'hash_en');

        final index = CompactCrossLocaleIndex.fromDictionaries([dict1, dict2]);
        expect(index.isComplete, isFalse); // only 2 of 13 locales
        expect(index.getCanonicalIds('Garrote del Debate'), {'12305'});
        expect(index.getCanonicalIds('Fischl'), {'10000031'});

        // Save to cache
        await cache.saveCrossLocaleIndex(index);

        // Load from cache
        final loaded = await cache.loadValidCrossLocaleIndex();
        expect(loaded, isNotNull);
        expect(loaded!.coverage.loadedLocales, {'es', 'en'});
        expect(loaded.getCanonicalIds('Debate Club'), {'12305'});
        expect(loaded.getCanonicalIds('Fischl'), {'10000031'});
        expect(loaded.getMatchingLocales('Fischl'), contains('es'));
        expect(loaded.getMatchingLocales('Fischl'), contains('en'));
      },
    );
  });

  group('Schema Migration v4 -> v5 Targeted Legacy Cohort Repair', () {
    late Directory tempDir;
    late File dbFile;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('wish_tracker_mig_test_');
      dbFile = File('${tempDir.path}\\migration_test.db');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('legacy synthetic rawLang=es becomes NULL, authentic captured rawLang=es remains es', () async {
      // Step 1: Initialize raw database at schemaVersion 4 with legacy and authentic rows
      final rawDb = sqlite3.open(dbFile.path);
      rawDb.execute('PRAGMA user_version = 4;');
      rawDb.execute('''
        CREATE TABLE accounts (
          id TEXT NOT NULL PRIMARY KEY,
          uid TEXT NOT NULL,
          server TEXT NOT NULL,
          label TEXT NOT NULL,
          nickname TEXT,
          created_at INTEGER NOT NULL,
          last_used_at INTEGER
        );
      ''');
      rawDb.execute('''
        CREATE TABLE import_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          account_id TEXT NOT NULL,
          source TEXT NOT NULL,
          source_lang TEXT,
          started_at INTEGER NOT NULL,
          completed_at INTEGER,
          records_detected INTEGER NOT NULL DEFAULT 0,
          records_added INTEGER NOT NULL DEFAULT 0,
          duplicates INTEGER NOT NULL DEFAULT 0,
          conflicts INTEGER NOT NULL DEFAULT 0,
          status TEXT NOT NULL DEFAULT 'completed',
          error_summary TEXT
        );
      ''');
      rawDb.execute('''
        CREATE TABLE wishes (
          id TEXT NOT NULL PRIMARY KEY,
          account_id TEXT NOT NULL,
          external_wish_id TEXT,
          time INTEGER NOT NULL,
          item_name TEXT NOT NULL,
          item_id TEXT,
          item_type TEXT NOT NULL,
          rarity INTEGER NOT NULL,
          gacha_type TEXT NOT NULL,
          banner_type TEXT NOT NULL,
          banner_id TEXT,
          banner_name TEXT,
          source TEXT NOT NULL,
          import_session_id TEXT,
          pity INTEGER NOT NULL DEFAULT 1,
          result TEXT NOT NULL DEFAULT 'unknown',
          previous_five_star_name TEXT,
          wishes_since_previous_five_star INTEGER,
          raw_lang TEXT,
          created_at INTEGER NOT NULL
        );
      ''');

      rawDb.execute(
        "INSERT INTO accounts VALUES ('acc_1', '123456789', 'America', 'Main', NULL, 1788600000, 1788600000);",
      );

      // Row A: Legacy synthetic row (created before cutover 1788745000, e.g. 1788670000, in a legacy session)
      rawDb.execute(
        "INSERT INTO import_sessions VALUES ('import_session_1788671618448', 'acc_1', 'automatic', 'es', 1788671618, 1788671618, 1, 1, 0, 0, 'completed', NULL);",
      );
      rawDb.execute(
        "INSERT INTO wishes VALUES ('wish_legacy', 'acc_1', '1001', 1788670000, 'Mona', NULL, 'character', 5, '301', 'character_event', NULL, NULL, 'automatic', 'import_session_1788671618448', 75, 'featured', NULL, NULL, 'es', 1788670000);",
      );

      // Row B: Authentic genuinely captured row (created after cutover, e.g. 1788800000, in a genuine session)
      rawDb.execute(
        "INSERT INTO import_sessions VALUES ('import_session_authentic', 'acc_1', 'automatic', 'es', 1788800000, 1788800000, 1, 1, 0, 0, 'completed', NULL);",
      );
      rawDb.execute(
        "INSERT INTO wishes VALUES ('wish_authentic', 'acc_1', '1002', 1788800000, 'Jean', NULL, 'character', 5, '301', 'character_event', NULL, NULL, 'automatic', 'import_session_authentic', 10, 'featured', NULL, NULL, 'es', 1788800000);",
      );

      rawDb.dispose();

      // Step 2: Open with AppDatabase (upgrades from version 4 to current)
      final appDb = AppDatabase(NativeDatabase(dbFile));
      final versionResult = await appDb
          .customSelect('PRAGMA user_version;')
          .getSingle();
      expect(versionResult.read<int>('user_version'), 11);

      // Step 3: Verify migration results
      final legacyWish = await appDb
          .customSelect("SELECT raw_lang FROM wishes WHERE id = 'wish_legacy';")
          .getSingle();
      final authenticWish = await appDb
          .customSelect(
            "SELECT raw_lang FROM wishes WHERE id = 'wish_authentic';",
          )
          .getSingle();

      expect(
        legacyWish.read<String?>('raw_lang'),
        isNull,
        reason: 'Legacy synthetic rawLang="es" must be cleaned to NULL',
      );
      expect(
        authenticWish.read<String?>('raw_lang'),
        'es',
        reason: 'Authentic captured rawLang="es" must be preserved as "es"',
      );

      final legacySession = await appDb
          .customSelect(
            "SELECT source_lang FROM import_sessions WHERE id = 'import_session_1788671618448';",
          )
          .getSingle();
      final authenticSession = await appDb
          .customSelect(
            "SELECT source_lang FROM import_sessions WHERE id = 'import_session_authentic';",
          )
          .getSingle();

      expect(
        legacySession.read<String?>('source_lang'),
        isNull,
        reason:
            'Legacy synthetic session sourceLang="es" must be cleaned to NULL',
      );
      expect(
        authenticSession.read<String?>('source_lang'),
        'es',
        reason: 'Authentic captured session sourceLang="es" must remain "es"',
      );

      await appDb.close();
    });
  }, skip: 'Obsolete pre-release migration; Wishi 1.0 starts at schema 1.');
}
