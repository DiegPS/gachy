// ignore_for_file: avoid_print
@Tags(['local-machine'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:wish_tracker/core/paths/app_paths.dart';
import 'package:wish_tracker/data/database/app_database.dart';
import 'package:wish_tracker/data/importers/uigf/service/uigf_transfer_service.dart';
import 'package:wish_tracker/data/reference/banner_catalog.dart';
import 'package:wish_tracker/data/reference/dictionary/canonical_identity_resolver.dart';
import 'package:wish_tracker/data/reference/dictionary/reference_cache.dart';
import 'package:wish_tracker/data/reference/dictionary/uigf_dictionary_provider.dart';
import 'package:wish_tracker/data/reference/reference_data_service.dart';
import 'package:wish_tracker/data/repositories/drift/drift_account_repository.dart';
import 'package:wish_tracker/data/repositories/drift/drift_wish_repository.dart';
import 'package:wish_tracker/domain/models/resolved_wish_identity.dart';
import 'package:wish_tracker/domain/models/wish.dart';

void main() {
  group('Phase 5.5 Real Production Database Reconciliation Audit', () {
    late File realDbFile;
    late Directory tempDir;
    late File tempDbFile;
    late AppDatabase db;
    late DriftWishRepository wishRepo;
    late DriftAccountRepository accountRepo;
    late ReferenceDataService refService;

    setUp(() async {
      realDbFile = await AppPaths.getDatabaseFile();
      if (!await realDbFile.exists()) {
        return; // Will be skipped in tests
      }

      // 100% ISOLATED TEMP CLONE: Production database is never touched or locked directly
      tempDir = await Directory.systemTemp.createTemp(
        'wish_tracker_phase_5_5_audit_',
      );
      tempDbFile = File('${tempDir.path}\\cloned_audit_wish_tracker.db');
      await realDbFile.copy(tempDbFile.path);

      db = AppDatabase(NativeDatabase(tempDbFile));
      wishRepo = DriftWishRepository(db);
      accountRepo = DriftAccountRepository(db);

      // Seed temp reference cache from system cache if present
      final defaultRefCacheDir = ReferenceCache().cacheDir;
      final tempCacheDir = Directory('${tempDir.path}\\ref_cache');
      if (await defaultRefCacheDir.exists()) {
        await tempCacheDir.create(recursive: true);
        await for (final f in defaultRefCacheDir.list()) {
          if (f is File) {
            await f.copy('${tempCacheDir.path}\\${p.basename(f.path)}');
          }
        }
      }

      final cache = ReferenceCache(cacheDir: tempCacheDir);
      final dictProvider = UigfDictionaryProvider(cache: cache);
      final resolver = CanonicalIdentityResolver(
        dictionaryProvider: dictProvider,
      );
      refService = ReferenceDataService(
        cache: cache,
        dictionaryProvider: dictProvider,
        resolver: resolver,
      );
    });

    tearDown(() async {
      if (await realDbFile.exists()) {
        await db.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });

    test('Audits the evolving real production DB and verifies resolution stability', () async {
      if (!await realDbFile.exists()) {
        // Skip gracefully if running on machine without local production DB
        return;
      }

      // 1. Account profiles & wish count audit
      final accounts = await accountRepo.getAllAccounts();
      expect(
        accounts,
        hasLength(2),
        reason: 'Production DB must contain exactly 2 accounts',
      );

      final accountA = accounts.firstWhere((a) => a.uid.endsWith('72'));
      final accountB = accounts.firstWhere((a) => a.uid.endsWith('36'));

      final wishesA = await wishRepo.getWishes(
        accountId: accountA.internalId,
        limit: 100000,
      );
      final wishesB = await wishRepo.getWishes(
        accountId: accountB.internalId,
        limit: 100000,
      );

      expect(wishesA, isNotEmpty);
      expect(wishesB, isNotEmpty);

      // 2. Measure rawItemId prevalence and verify schema v5 raw_lang cleanup
      final allWishes = [...wishesA, ...wishesB];
      final rawWithId = allWishes.where((w) => w.rawItemId != null).length;
      final rawWithoutId = allWishes.where((w) => w.rawItemId == null).length;
      final rawWithLanguage = allWishes
          .where((w) => w.rawLang?.trim().isNotEmpty == true)
          .length;

      // In HoYoverse getGachaLog payloads, raw item_id is always absent
      expect(
        rawWithId,
        0,
        reason: 'HoYoverse getGachaLog does not deliver raw item_id',
      );
      expect(rawWithoutId, allWishes.length);

      // Legacy rows must not contain the old synthetic Spanish backfill.
      // Modern imports may legitimately persist a source language.
      final rawLangCountResult = await db
          .customSelect(
            "SELECT count(*) as count FROM wishes WHERE raw_lang = 'es' AND import_session_id IS NULL;",
          )
          .getSingle();
      final syntheticLegacyRawLangCount = rawLangCountResult.read<int>('count');
      expect(
        syntheticLegacyRawLangCount,
        0,
        reason:
            'Legacy rows must have raw_lang == NULL; no synthetic "es" allowed',
      );

      // 3. Ensure complete reference coverage across all 13 supported UIGF dictionary locales
      await refService.ensureAllSupportedDictionariesLoaded();
      final coverage = refService.crossLocaleCoverage;

      final sortedLoaded = coverage.loadedLocales.toList()..sort();
      final sortedRequired = coverage.requiredLocales.toList()..sort();

      print('================ AUDIT REFERENCE COVERAGE ================');
      print('Loaded/Reference Locales (${sortedLoaded.length}): $sortedLoaded');
      print('Required Locales (${sortedRequired.length}): $sortedRequired');
      print(
        'Cross-Locale Coverage Complete: ${coverage.isComplete ? "YES" : "NO"}',
      );
      print('==========================================================');

      expect(
        coverage.isComplete,
        isTrue,
        reason: 'All 13 supported UIGF dictionary locales must be loaded for cross-locale audit',
      );

      // 4. Resolve canonical identities for every current wish.
      final enrichedWishes = await refService.enrichWishesWithCanonicalIdentity(
        allWishes,
      );
      expect(enrichedWishes, hasLength(allWishes.length));

      int rawApiCount = 0;
      int uigfDictSourceLocaleCount = 0;
      int uigfDictCrossLocaleUniqueCount = 0;
      int catalogFallbackCount = 0;
      int ambiguousCount = 0;
      int unresolvedCount = 0;
      int unsupportedCount = 0;

      for (final w in enrichedWishes) {
        final identity = w.resolvedIdentity;
        final idState = identity?.state ?? IdentityResolutionState.unresolved;
        final source = identity?.resolutionSource;

        if (idState == IdentityResolutionState.resolved) {
          switch (source) {
            case IdentityResolutionSource.api:
              rawApiCount++;
              break;
            case IdentityResolutionSource.uigfDictionary:
              uigfDictSourceLocaleCount++;
              break;
            case IdentityResolutionSource.uigfDictionaryCrossLocaleUnique:
              uigfDictCrossLocaleUniqueCount++;
              break;
            case IdentityResolutionSource.catalogNameFallback:
              catalogFallbackCount++;
              break;
            default:
              break;
          }
        } else if (idState == IdentityResolutionState.ambiguous) {
          ambiguousCount++;
        } else if (idState == IdentityResolutionState.unsupportedLocale) {
          unsupportedCount++;
        } else {
          unresolvedCount++;
        }
      }

      final resolvedTotal =
          rawApiCount +
          uigfDictSourceLocaleCount +
          uigfDictCrossLocaleUniqueCount +
          catalogFallbackCount;

      // Resolution results
      print('================ AUDIT PROVENANCE BREAKDOWN ================');
      print('Total Wishes in Production DB: ${allWishes.length}');
      print('Account A (UID ${accountA.uid}): ${wishesA.length}');
      print('Account B (UID ${accountB.uid}): ${wishesB.length}');
      print('Raw with ID: $rawWithId, Raw without ID: $rawWithoutId');
      print('1. Raw API ID (rawApi): $rawApiCount');
      print(
        '2. UIGF Dictionary Source Locale (uigfDictionary): $uigfDictSourceLocaleCount',
      );
      print(
        '3. UIGF Dictionary Cross-Locale Unique (uigfDictionaryCrossLocaleUnique): $uigfDictCrossLocaleUniqueCount',
      );
      print(
        '4. Historical Catalog Fallback (catalogNameFallback): $catalogFallbackCount',
      );
      print('5. Ambiguous (ambiguous): $ambiguousCount');
      print('6. Unresolved (unresolved): $unresolvedCount');
      print('7. Unsupported Locale (unsupportedLocale): $unsupportedCount');
      print(
        'Canonical Resolution: $resolvedTotal / ${allWishes.length} (${(resolvedTotal / allWishes.length * 100).toStringAsFixed(2)}%)',
      );
      print('============================================================');

      expect(
        rawApiCount,
        0,
        reason: 'HoYoverse getGachaLog does not deliver raw item_id',
      );
      expect(
        uigfDictSourceLocaleCount,
        rawWithLanguage,
        reason: 'Every modern row carrying rawLang should resolve through its source locale',
      );
      expect(
        uigfDictSourceLocaleCount + uigfDictCrossLocaleUniqueCount,
        greaterThan(allWishes.length * 0.99),
        reason: 'Over 99% of authentic items must resolve through UIGF dictionaries',
      );
      expect(
        ambiguousCount,
        0,
        reason: 'There must be ZERO ambiguous collisions',
      );
      expect(unsupportedCount, 0, reason: 'Zero unsupported locales');
      expect(
        unresolvedCount,
        0,
        reason: 'Zero unresolved items in authentic production dataset',
      );
      expect(
        resolvedTotal,
        allWishes.length,
        reason: 'Every authentic wish must resolve to a canonical identity',
      );

      // 5. FIVE-STAR OUTCOME STABILITY INVARIANT
      // Zero 5-star outcomes can change from Featured <-> OffBanner
      final fiveStars = allWishes.where((w) => w.rarity == 5).toList();
      expect(fiveStars, isNotEmpty);

      for (final rawFiveStar in fiveStars) {
        final resolved = await refService.resolveWishIdentity(rawFiveStar);
        final canonicalId = resolved.canonicalItemId;
        expect(
          canonicalId,
          isNotNull,
          reason: 'Every 5-star must have a resolved canonical ID',
        );

        // Check outcome consistency with BannerCatalog
        final banner = BannerCatalog.findActiveBanner(
          wishTimeUtc: rawFiveStar.time,
          gachaType: rawFiveStar.gachaType,
        );

        if (banner != null) {
          final isFeaturedByName =
              BannerCatalog.normalizeName(banner.featuredName) ==
              BannerCatalog.normalizeName(rawFiveStar.itemName);
          final isFeaturedById = banner.featuredItemId == canonicalId;

          expect(
            isFeaturedById,
            isFeaturedByName,
            reason:
                'Outcome classification for 5-star "${rawFiveStar.itemName}" must remain invariant whether resolved by ID ($canonicalId) or by Name (${banner.featuredName})',
          );
        }
      }

      // 6. UIGF Export Quality Improvement
      final transferService = UigfTransferService(
        wishRepository: wishRepo,
        accountRepository: accountRepo,
        database: db,
        referenceDataService: refService,
      );

      final exportSummary = await transferService.exportAccountsToUigf(
        accountIds: [accountA.internalId, accountB.internalId],
        now: DateTime.utc(2026, 9, 6),
      );

      expect(exportSummary.totalWishes, allWishes.length);
      expect(exportSummary.totalAccounts, accounts.length);
      print(
        'UIGF Export Unresolved Item IDs: ${exportSummary.unresolvedItemIds} / ${allWishes.length}',
      );
      print('===============================================');
      // Previously without dictionary, all wishes exported with empty item_id.
      // With dictionary enrichment, unresolved item IDs must drop drastically
      expect(
        exportSummary.unresolvedItemIds,
        lessThan(10),
        reason: 'Unresolved item IDs on export should drop from 2,281 to <10',
      );
    });
  });
}
