import '../../../domain/models/wish.dart';
import '../banner_catalog.dart';
import 'compact_cross_locale_index.dart';
import 'uigf_dictionary.dart';
import 'uigf_dictionary_locale_mapper.dart';
import 'uigf_dictionary_provider.dart';

/// Represents a conflict between raw HoYoverse provenance and community dictionary data.
class ReferenceDataConflict {
  final String rawItemId;
  final String itemName;
  final String? dictionaryItemId;
  final String description;
  final DateTime occurredAt;

  ReferenceDataConflict({
    required this.rawItemId,
    required this.itemName,
    this.dictionaryItemId,
    required this.description,
    DateTime? occurredAt,
  }) : occurredAt = occurredAt ?? DateTime.now().toUtc();

  @override
  String toString() =>
      'ReferenceDataConflict(raw: $rawItemId, item: "$itemName", dict: $dictionaryItemId, msg: $description)';
}

/// Canonical Identity Resolution Engine implementing Phase 5.5 rules:
/// 1. RAW API ID ALWAYS WINS (provenance = rawApi).
/// 2. If raw item_id is empty and source locale is provided:
///    - Unsupported locales (e.g. it-it, tr-tr) -> unsupportedLocale.
///    - Supported locale exact dictionary match -> uigfDictionary (Source Locale).
///    - Ambiguous collision -> ambiguous.
/// 3. If raw item_id is empty and source locale is UNKNOWN (legacy rows):
///    - Cross-Locale Unique Resolution across all available dictionaries.
///    - uniqueCanonicalIds.length == 1 -> uigfDictionaryCrossLocaleUnique (rawLang remains null).
///    - uniqueCanonicalIds.length > 1 -> ambiguous.
/// 4. Audited Historical Catalog Fallback (if no dictionary matches).
/// 5. No verified match -> canonicalItemId = null, state = unresolved.
/// 6. Never fabricate language or IDs; never use fuzzy matching.
class CanonicalIdentityResolver {
  final UigfDictionaryProvider? dictionaryProvider;
  final List<ReferenceDataConflict> _conflicts = [];

  static const int resolverVersion = 1;

  CanonicalIdentityResolver({this.dictionaryProvider});

  List<ReferenceDataConflict> get recordedConflicts =>
      List.unmodifiable(_conflicts);

  void clearConflicts() => _conflicts.clear();

  /// Resolves identity for a domain [Wish].
  Future<ResolvedWishIdentity> resolveWish(
    Wish wish, {
    UigfDictionary? dictionary,
    Iterable<UigfDictionary>? crossLocaleDictionaries,
    CrossLocaleCoverage? crossLocaleCoverage,
    CompactCrossLocaleIndex? crossLocaleIndex,
  }) async {
    return resolve(
      rawItemId: wish.rawItemId,
      itemName: wish.itemName,
      rawLang: wish.rawLang,
      dictionary: dictionary,
      crossLocaleDictionaries: crossLocaleDictionaries,
      crossLocaleCoverage: crossLocaleCoverage,
      crossLocaleIndex: crossLocaleIndex,
    );
  }

  /// Low-level identity resolution.
  Future<ResolvedWishIdentity> resolve({
    String? rawItemId,
    required String itemName,
    String? rawLang,
    UigfDictionary? dictionary,
    Iterable<UigfDictionary>? crossLocaleDictionaries,
    CrossLocaleCoverage? crossLocaleCoverage,
    CompactCrossLocaleIndex? crossLocaleIndex,
  }) async {
    final cleanRaw = rawItemId?.trim();

    // ------------------------------------------------------------------------
    // Rule 1: RAW API ID ALWAYS WINS
    // A valid non-empty numeric HoYoverse raw item_id is canonical even when
    // community dictionaries do not know it yet.
    // ------------------------------------------------------------------------
    if (cleanRaw != null &&
        cleanRaw.isNotEmpty &&
        RegExp(r'^\d+$').hasMatch(cleanRaw) &&
        cleanRaw != '0') {
      final canonicalName =
          BannerCatalog.getCanonicalName(cleanRaw) ?? itemName;

      // Emit ReferenceDataConflict if community dictionary contradicts raw HoYoverse ID
      if (dictionary != null) {
        final dictLookup = dictionary.lookupDetailed(itemName);
        if (dictLookup is ResolvedLookupResult &&
            dictLookup.canonicalItemId != cleanRaw) {
          _conflicts.add(
            ReferenceDataConflict(
              rawItemId: cleanRaw,
              itemName: itemName,
              dictionaryItemId: dictLookup.canonicalItemId,
              description:
                  'Raw HoYoverse ID ($cleanRaw) contradicts community dictionary ID (${dictLookup.canonicalItemId}) for "$itemName". Raw API ID wins.',
            ),
          );
        }
      }

      return ResolvedWishIdentity(
        rawItemId: cleanRaw,
        canonicalItemId: cleanRaw,
        canonicalName: canonicalName,
        resolutionSource: IdentityResolutionSource.api,
        state: IdentityResolutionState.resolved,
        catalogVersion: resolverVersion,
        resolvedAt: DateTime.now().toUtc(),
      );
    }

    // ------------------------------------------------------------------------
    // Rule 2: KNOWN SOURCE LOCALE PROVENANCE
    // When the raw source language was legitimately recorded, match against that
    // specific dictionary without guessing.
    // ------------------------------------------------------------------------
    if (rawLang != null && rawLang.trim().isNotEmpty) {
      final dictLang = UigfDictionaryLocaleMapper.toDictionaryLang(rawLang);
      if (dictLang == null) {
        // Unsupported locale (e.g. it-it, tr-tr): strictly unsupported, no English fallback
        return ResolvedWishIdentity(
          rawItemId: null,
          canonicalItemId: null,
          canonicalName: itemName,
          resolutionSource: IdentityResolutionSource.unknown,
          state: IdentityResolutionState.unsupportedLocale,
          catalogVersion: resolverVersion,
          resolvedAt: DateTime.now().toUtc(),
        );
      }

      final dict =
          dictionary ?? await dictionaryProvider?.getDictionary(dictLang);
      if (dict != null) {
        final lookup = dict.lookupDetailed(itemName);
        switch (lookup) {
          case ResolvedLookupResult(:final canonicalItemId):
            final canonicalName =
                BannerCatalog.getCanonicalName(canonicalItemId) ?? itemName;
            return ResolvedWishIdentity(
              rawItemId: null,
              canonicalItemId: canonicalItemId,
              canonicalName: canonicalName,
              resolutionSource: IdentityResolutionSource.uigfDictionary,
              state: IdentityResolutionState.resolved,
              catalogVersion: resolverVersion,
              dictionarySource: 'uigf-dict:$dictLang',
              dictionaryHash: dict.sha256,
              resolvedAt: DateTime.now().toUtc(),
            );
          case AmbiguousLookupResult():
            return ResolvedWishIdentity(
              rawItemId: null,
              canonicalItemId: null,
              canonicalName: itemName,
              resolutionSource: IdentityResolutionSource.unknown,
              state: IdentityResolutionState.ambiguous,
              catalogVersion: resolverVersion,
              dictionarySource: 'uigf-dict:$dictLang',
              dictionaryHash: dict.sha256,
              resolvedAt: DateTime.now().toUtc(),
            );
          case NotFoundLookupResult():
            break; // Continue to Historical Catalog Fallback (Rule 4)
        }
      }
    }

    // ------------------------------------------------------------------------
    // Rule 3: LEGACY CROSS-LOCALE UNIQUE RESOLUTION (rawLang == null)
    // When the original source language was not preserved, cross-locale uniqueness
    // can ONLY be claimed if reference coverage is verified COMPLETE across all
    // 13 supported UIGF dictionary locales.
    // If coverage is incomplete:
    //   - Do NOT claim uigfDictionaryCrossLocaleUnique provenance.
    //   - Fallback to audited Historical Catalog (Rule 4).
    //   - If catalog match is also absent: return incompleteReferenceCoverage.
    // Never fabricate or persist a guessed language.
    // ------------------------------------------------------------------------
    if (rawLang == null || rawLang.trim().isEmpty) {
      final CrossLocaleCoverage coverage;
      if (crossLocaleIndex != null) {
        coverage = crossLocaleIndex.coverage;
      } else if (crossLocaleCoverage != null) {
        coverage = crossLocaleCoverage;
      } else {
        final dicts =
            crossLocaleDictionaries ??
            (dictionary != null ? [dictionary] : const <UigfDictionary>[]);
        coverage = CrossLocaleCoverage(
          loadedLocales: dicts.map((d) => d.lang).toSet(),
        );
      }

      if (coverage.isComplete) {
        final Set<String> candidateIds;
        final List<String> matchingLocales;
        String? matchedHash;

        if (crossLocaleIndex != null) {
          candidateIds = crossLocaleIndex.getCanonicalIds(itemName);
          matchingLocales = crossLocaleIndex.getMatchingLocales(itemName);
          matchedHash = crossLocaleIndex.getDictionaryHash(itemName);
        } else {
          final dicts =
              crossLocaleDictionaries ??
              (dictionary != null ? [dictionary] : const <UigfDictionary>[]);
          candidateIds = <String>{};
          matchingLocales = <String>[];
          for (final d in dicts) {
            final res = d.lookupDetailed(itemName);
            if (res is ResolvedLookupResult) {
              candidateIds.add(res.canonicalItemId);
              matchingLocales.add(d.lang);
              matchedHash ??= d.sha256;
            } else if (res is AmbiguousLookupResult) {
              candidateIds.addAll(res.candidateIds);
            }
          }
        }

        if (candidateIds.length == 1) {
          final canonicalId = candidateIds.first;
          final canonicalName =
              BannerCatalog.getCanonicalName(canonicalId) ?? itemName;
          return ResolvedWishIdentity(
            rawItemId: null,
            canonicalItemId: canonicalId,
            canonicalName: canonicalName,
            resolutionSource:
                IdentityResolutionSource.uigfDictionaryCrossLocaleUnique,
            state: IdentityResolutionState.resolved,
            catalogVersion: resolverVersion,
            dictionarySource: 'uigf-dict-cross:${matchingLocales.join(",")}',
            dictionaryHash: matchedHash,
            resolvedAt: DateTime.now().toUtc(),
          );
        } else if (candidateIds.length > 1) {
          // Conflicting canonical IDs across different languages: genuinely ambiguous
          return ResolvedWishIdentity(
            rawItemId: null,
            canonicalItemId: null,
            canonicalName: itemName,
            resolutionSource: IdentityResolutionSource.unknown,
            state: IdentityResolutionState.ambiguous,
            catalogVersion: resolverVersion,
            dictionarySource: 'uigf-dict-cross:${matchingLocales.join(",")}',
            resolvedAt: DateTime.now().toUtc(),
          );
        }
        // If candidateIds is empty, fall through to Historical Catalog Fallback (Rule 4)
      } else {
        // Coverage is incomplete: CANNOT assert cross-locale uniqueness across all 13 locales.
        // Fallback directly to audited Historical Catalog (Rule 4).
        final catalogId = BannerCatalog.findItemId(itemName);
        if (catalogId != null) {
          final canonicalName =
              BannerCatalog.getCanonicalName(catalogId) ?? itemName;
          return ResolvedWishIdentity(
            rawItemId: null,
            canonicalItemId: catalogId,
            canonicalName: canonicalName,
            resolutionSource: IdentityResolutionSource.catalogNameFallback,
            state: IdentityResolutionState.resolved,
            catalogVersion: resolverVersion,
            resolvedAt: DateTime.now().toUtc(),
          );
        }

        return ResolvedWishIdentity(
          rawItemId: null,
          canonicalItemId: null,
          canonicalName: itemName,
          resolutionSource: IdentityResolutionSource.unknown,
          state: IdentityResolutionState.incompleteReferenceCoverage,
          catalogVersion: resolverVersion,
          resolvedAt: DateTime.now().toUtc(),
        );
      }
    }

    // ------------------------------------------------------------------------
    // Rule 4: AUDITED HISTORICAL CATALOG FALLBACK
    // ------------------------------------------------------------------------
    final catalogId = BannerCatalog.findItemId(itemName);
    if (catalogId != null) {
      final canonicalName =
          BannerCatalog.getCanonicalName(catalogId) ?? itemName;
      return ResolvedWishIdentity(
        rawItemId: null,
        canonicalItemId: catalogId,
        canonicalName: canonicalName,
        resolutionSource: IdentityResolutionSource.catalogNameFallback,
        state: IdentityResolutionState.resolved,
        catalogVersion: resolverVersion,
        resolvedAt: DateTime.now().toUtc(),
      );
    }

    // ------------------------------------------------------------------------
    // Rule 5: UNRESOLVED (No verified match across dictionaries or catalog)
    // ------------------------------------------------------------------------
    return ResolvedWishIdentity(
      rawItemId: null,
      canonicalItemId: null,
      canonicalName: itemName,
      resolutionSource: IdentityResolutionSource.unknown,
      state: IdentityResolutionState.unresolved,
      catalogVersion: resolverVersion,
      resolvedAt: DateTime.now().toUtc(),
    );
  }
}
