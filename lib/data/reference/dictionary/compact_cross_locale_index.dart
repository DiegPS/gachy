import '../banner_catalog.dart';
import 'cross_locale_coverage.dart';
import 'uigf_dictionary.dart';
import 'uigf_dictionary_locale_mapper.dart';

/// Compact precomputed in-memory cross-locale index generated across all loaded UIGF dictionaries.
class CompactCrossLocaleIndex {
  final Map<String, Set<String>> _nameToCanonicalIds;
  final Map<String, List<String>> _nameToLocales;
  final Map<String, String> _nameToHash;
  final CrossLocaleCoverage coverage;

  CompactCrossLocaleIndex._(
    this._nameToCanonicalIds,
    this._nameToLocales,
    this._nameToHash,
    this.coverage,
  );

  /// Builds a compact cross-locale index from a collection of [UigfDictionary] instances.
  factory CompactCrossLocaleIndex.fromDictionaries(
    Iterable<UigfDictionary> dictionaries, {
    CrossLocaleCoverage? coverage,
  }) {
    final nameToCanonicalIds = <String, Set<String>>{};
    final nameToLocales = <String, List<String>>{};
    final nameToHash = <String, String>{};
    final loaded = <String>{};

    for (final dict in dictionaries) {
      loaded.add(dict.lang);
      for (final entry in dict.exactNameToId.entries) {
        final norm = BannerCatalog.normalizeName(entry.key);
        nameToCanonicalIds.putIfAbsent(norm, () => <String>{}).add(entry.value);
        final locales = nameToLocales.putIfAbsent(norm, () => <String>[]);
        if (!locales.contains(dict.lang)) {
          locales.add(dict.lang);
        }
        if (dict.sha256 != null) {
          nameToHash.putIfAbsent(norm, () => dict.sha256!);
        }
      }
    }

    final cov = coverage ?? CrossLocaleCoverage(loadedLocales: loaded);
    return CompactCrossLocaleIndex._(
      nameToCanonicalIds,
      nameToLocales,
      nameToHash,
      cov,
    );
  }

  bool get isComplete => coverage.isComplete;

  Set<String> getCanonicalIds(String itemName) {
    final norm = BannerCatalog.normalizeName(itemName);
    return _nameToCanonicalIds[norm] ?? const {};
  }

  List<String> getMatchingLocales(String itemName) {
    final norm = BannerCatalog.normalizeName(itemName);
    return _nameToLocales[norm] ?? const [];
  }

  String? getDictionaryHash(String itemName) {
    final norm = BannerCatalog.normalizeName(itemName);
    return _nameToHash[norm];
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': 1,
    'loadedLocales': coverage.loadedLocales.toList()..sort(),
    'requiredLocales': coverage.requiredLocales.toList()..sort(),
    'nameToCanonicalIds': _nameToCanonicalIds.map(
      (k, v) => MapEntry(k, v.toList()..sort()),
    ),
    'nameToLocales': _nameToLocales,
    'nameToHash': _nameToHash,
  };

  factory CompactCrossLocaleIndex.fromJson(Map<String, dynamic> json) {
    final loaded =
        (json['loadedLocales'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        const {};
    final required =
        (json['requiredLocales'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        UigfDictionaryLocaleMapper.supportedDictionaryLanguages;
    final rawIds = json['nameToCanonicalIds'] as Map<String, dynamic>? ?? {};
    final nameToCanonicalIds = <String, Set<String>>{};
    for (final e in rawIds.entries) {
      if (e.value is List) {
        nameToCanonicalIds[e.key] = (e.value as List)
            .map((x) => x.toString())
            .toSet();
      }
    }
    final rawLocales = json['nameToLocales'] as Map<String, dynamic>? ?? {};
    final nameToLocales = <String, List<String>>{};
    for (final e in rawLocales.entries) {
      if (e.value is List) {
        nameToLocales[e.key] = (e.value as List)
            .map((x) => x.toString())
            .toList();
      }
    }
    final rawHash = json['nameToHash'] as Map<String, dynamic>? ?? {};
    final nameToHash = rawHash.map((k, v) => MapEntry(k, v.toString()));

    return CompactCrossLocaleIndex._(
      nameToCanonicalIds,
      nameToLocales,
      nameToHash,
      CrossLocaleCoverage(loadedLocales: loaded, requiredLocales: required),
    );
  }
}
