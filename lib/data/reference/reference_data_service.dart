import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/wish.dart';
import 'banner_catalog.dart';
import 'dictionary/canonical_identity_resolver.dart';
import 'dictionary/compact_cross_locale_index.dart';
import 'dictionary/reference_cache.dart';
import 'dictionary/uigf_dictionary.dart';
import 'dictionary/uigf_dictionary_locale_mapper.dart';
import 'dictionary/uigf_dictionary_provider.dart';
import 'feed/banner_catalog_reconciler.dart';
import 'feed/banner_feed_provider.dart';
import 'feed/current_banner_watcher_models.dart';
import 'feed/historical_banner_feed_provider.dart';

final referenceDataServiceProvider = Provider<ReferenceDataService>((ref) {
  // Initialization is deliberately owned by the feature that needs an
  // observable result. Fire-and-forget initialization here could race the
  // Overview provider and leave the current banner stale until restart.
  return ReferenceDataService();
});

/// Central coordinator for all Phase 5.5 Reference Data operations.
///
/// Ensures:
/// 1. Strict offline-first lifecycle: pre-loads from local disk cache immediately.
/// 2. Raw vs derived separation: SQLite wishes remain immutable; canonical identity is enriched in-memory.
/// 3. Additive reconciliation: CurrentBannerWatcher snapshots enrich but never delete historical banners.
/// 4. Defensive locale mapping & conflict tracking.
class ReferenceDataService {
  final UigfDictionaryProvider dictionaryProvider;
  final BannerFeedProvider bannerFeedProvider;
  final HistoricalBannerFeedProvider historicalBannerFeedProvider;
  final CanonicalIdentityResolver resolver;
  final BannerCatalogReconciler reconciler;
  final ReferenceCache cache;

  // In-memory cache of loaded dictionaries by UIGF language code
  final Map<String, UigfDictionary> _loadedDictionaries = {};
  CompactCrossLocaleIndex? _crossLocaleIndex;
  List<BannerEntry> _historicalFeed = const [];
  List<CurrentBannerWatcherEntry> _currentFeed = const [];

  /// Returns current cross-locale coverage metadata.
  CrossLocaleCoverage get crossLocaleCoverage =>
      _crossLocaleIndex?.coverage ??
      CrossLocaleCoverage(loadedLocales: _loadedDictionaries.keys.toSet());

  void _rebuildIndex() {
    _crossLocaleIndex = CompactCrossLocaleIndex.fromDictionaries(
      _loadedDictionaries.values,
    );
  }

  ReferenceDataService({
    UigfDictionaryProvider? dictionaryProvider,
    BannerFeedProvider? bannerFeedProvider,
    HistoricalBannerFeedProvider? historicalBannerFeedProvider,
    CanonicalIdentityResolver? resolver,
    BannerCatalogReconciler? reconciler,
    ReferenceCache? cache,
  }) : cache = cache ?? ReferenceCache(),
       dictionaryProvider =
           dictionaryProvider ??
           UigfDictionaryProvider(cache: cache ?? ReferenceCache()),
       bannerFeedProvider =
           bannerFeedProvider ??
           BannerFeedProvider(cache: cache ?? ReferenceCache()),
       historicalBannerFeedProvider =
           historicalBannerFeedProvider ??
           HistoricalBannerFeedProvider(cache: cache ?? ReferenceCache()),
       reconciler = reconciler ?? BannerCatalogReconciler(),
       resolver =
           resolver ??
           CanonicalIdentityResolver(
             dictionaryProvider:
                 dictionaryProvider ??
                 UigfDictionaryProvider(cache: cache ?? ReferenceCache()),
           );

  /// All recorded conflicts between HoYoverse raw provenance, dictionaries, and banner feeds.
  List<ReferenceDataConflict> get allConflicts => [
    ...resolver.recordedConflicts,
    ...reconciler.recordedConflicts,
  ];

  void clearConflicts() {
    resolver.clearConflicts();
    reconciler.clearConflicts();
  }

  /// Initializes reference data offline-first without blocking startup.
  ///
  /// 1. Immediately checks local cache for CurrentBannerWatcher snapshot and reconciles with BannerCatalog.
  /// 2. If [backgroundRefresh] is true, launches a non-blocking background fetch.
  Future<void> initialize({bool backgroundRefresh = true}) async {
    // 1. Instant offline reconciliation from local cache
    try {
      _historicalFeed = await historicalBannerFeedProvider.getHistoricalFeed();
      _currentFeed = await bannerFeedProvider.getBannerFeed(
        forceRefresh: false,
      );
      _reconcileBannerSources();
    } catch (_) {
      // Local cache missing or corrupt: historical baseline remains authoritative
    }

    // 2. Offline preload of cached dictionaries and global cross-locale index
    try {
      await ensureDictionariesLoaded();
      await ensureCrossLocaleIndexLoaded();
    } catch (_) {}

    // 3. Optional non-blocking background update
    if (backgroundRefresh) {
      // Fire-and-forget background sync
      syncBannerFeed(forceRefresh: false).catchError((_) {});
    }
  }

  /// Syncs promotional banner snapshots from CurrentBannerWatcher and updates [BannerCatalog].
  Future<void> syncBannerFeed({bool forceRefresh = false}) async {
    final history = await historicalBannerFeedProvider.getHistoricalFeed(
      forceRefresh: forceRefresh,
    );
    final current = await bannerFeedProvider.getBannerFeed(
      forceRefresh: forceRefresh,
    );
    if (history.isNotEmpty) _historicalFeed = history;
    if (current.isNotEmpty) _currentFeed = current;
    _reconcileBannerSources();
  }

  void _reconcileBannerSources() {
    final baseline = <BannerEntry>[
      ...BannerCatalog.historicalBanners,
      ..._historicalFeed,
    ];
    final reconciled = reconciler.reconcile(
      historicalBanners: baseline,
      remoteEntries: _currentFeed,
    );
    BannerCatalog.registerDynamicBanners(reconciled);
  }

  /// Retrieves or loads the dictionary for [rawLocale].
  Future<UigfDictionary?> getDictionary(
    String? rawLocale, {
    bool forceRefresh = false,
  }) async {
    final lang = UigfDictionaryLocaleMapper.toDictionaryLang(rawLocale);
    if (lang == null) return null;

    if (!forceRefresh && _loadedDictionaries.containsKey(lang)) {
      return _loadedDictionaries[lang];
    }

    final dict = await dictionaryProvider.getDictionary(
      rawLocale,
      forceRefresh: forceRefresh,
    );
    if (dict != null) {
      _loadedDictionaries[lang] = dict;
      _rebuildIndex();
    }
    return dict;
  }

  /// Preloads or ensures all cached dictionaries (or specific [langs]) are loaded into memory.
  Future<void> ensureDictionariesLoaded({List<String>? langs}) async {
    final targetLangs = langs ?? await cache.listCachedLangs();
    for (final lang in targetLangs) {
      if (!_loadedDictionaries.containsKey(lang)) {
        final dict = await dictionaryProvider.getDictionary(lang);
        if (dict != null) {
          _loadedDictionaries[lang] = dict;
        }
      }
    }
    _rebuildIndex();
  }

  /// Preloads all 13 supported UIGF dictionary locales into memory for complete cross-locale coverage.
  Future<void> ensureAllSupportedDictionariesLoaded() async {
    for (final lang
        in UigfDictionaryLocaleMapper.supportedDictionaryLanguages) {
      if (!_loadedDictionaries.containsKey(lang)) {
        final dict = await dictionaryProvider.getDictionary(lang);
        if (dict != null) {
          _loadedDictionaries[lang] = dict;
        }
      }
    }
    _rebuildIndex();
  }

  /// Ensures the compact global cross-locale index is loaded, either from disk cache
  /// or generated by preloading the 13 supported UIGF dictionaries.
  Future<CompactCrossLocaleIndex?> ensureCrossLocaleIndexLoaded() async {
    if (_crossLocaleIndex != null && _crossLocaleIndex!.isComplete) {
      return _crossLocaleIndex;
    }

    // 1. Try loading cached compact index from disk
    final cachedIndex = await cache.loadValidCrossLocaleIndex();
    if (cachedIndex != null && cachedIndex.isComplete) {
      _crossLocaleIndex = cachedIndex;
      return cachedIndex;
    }

    // 2. Otherwise load all 13 supported dictionaries and generate index
    await ensureAllSupportedDictionariesLoaded();
    if (_crossLocaleIndex != null && _crossLocaleIndex!.isComplete) {
      try {
        await cache.saveCrossLocaleIndex(_crossLocaleIndex!);
      } catch (_) {}
    }
    return _crossLocaleIndex;
  }

  /// Resolves the canonical identity for an existing domain [Wish].
  Future<ResolvedWishIdentity> resolveWishIdentity(Wish wish) async {
    UigfDictionary? dict;
    if (wish.rawLang != null) {
      dict = await getDictionary(wish.rawLang);
    }
    return resolver.resolveWish(
      wish,
      dictionary: dict,
      crossLocaleDictionaries: _loadedDictionaries.values,
      crossLocaleCoverage: crossLocaleCoverage,
      crossLocaleIndex: _crossLocaleIndex,
    );
  }

  /// Resolves identity directly from raw properties.
  Future<ResolvedWishIdentity> resolveIdentity({
    String? rawItemId,
    required String itemName,
    String? rawLang,
  }) async {
    UigfDictionary? dict;
    if (rawLang != null) {
      dict = await getDictionary(rawLang);
    }
    return resolver.resolve(
      rawItemId: rawItemId,
      itemName: itemName,
      rawLang: rawLang,
      dictionary: dict,
      crossLocaleDictionaries: _loadedDictionaries.values,
      crossLocaleCoverage: crossLocaleCoverage,
      crossLocaleIndex: _crossLocaleIndex,
    );
  }

  /// Enriches a list of wishes with their canonical identities in-memory.
  ///
  /// Grouped by [rawLang] to preload required dictionaries efficiently.
  Future<List<Wish>> enrichWishesWithCanonicalIdentity(
    List<Wish> wishes,
  ) async {
    if (wishes.isEmpty) return const [];

    // Preload required dictionaries for unique locales in this batch
    final uniqueLangs = wishes
        .map((w) => w.rawLang)
        .where((l) => l != null && l.isNotEmpty)
        .cast<String>()
        .toSet();

    for (final rawLang in uniqueLangs) {
      await getDictionary(rawLang);
    }

    // If there are wishes with missing rawLang (legacy rows), ensure the global cross-locale
    // index is loaded with verified coverage across the 13 supported dictionaries.
    final hasLegacyOrUnsetLang = wishes.any(
      (w) => w.rawLang == null || w.rawLang!.trim().isEmpty,
    );
    if (hasLegacyOrUnsetLang) {
      await ensureCrossLocaleIndexLoaded();
    }

    final enriched = <Wish>[];
    for (final wish in wishes) {
      final identity = await resolveWishIdentity(wish);
      enriched.add(wish.copyWith(resolvedIdentity: identity));
    }

    return enriched;
  }
}
