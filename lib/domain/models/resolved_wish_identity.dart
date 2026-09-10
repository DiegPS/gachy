/// Derived wish identity separation according to Phase 3.2.3 and Phase 5.5 specifications.
/// Distinguishes authentic raw item ID provenance from dictionary and catalog alias resolution.
library;

export '../../data/reference/dictionary/cross_locale_coverage.dart';

enum IdentityResolutionState {
  resolved,
  unresolved,
  ambiguous,
  unsupportedLocale,
  incompleteReferenceCoverage;

  String get displayName {
    switch (this) {
      case IdentityResolutionState.resolved:
        return 'Resolved';
      case IdentityResolutionState.unresolved:
        return 'Unresolved';
      case IdentityResolutionState.ambiguous:
        return 'Ambiguous';
      case IdentityResolutionState.unsupportedLocale:
        return 'Unsupported Locale';
      case IdentityResolutionState.incompleteReferenceCoverage:
        return 'Incomplete Reference Coverage';
    }
  }
}

enum IdentityResolutionSource {
  /// Provided directly by HoYoverse gacha API payload (rawApi).
  api,

  /// Resolved through localized UIGF dictionary matching wish's authentic rawLang.
  uigfDictionary,

  /// Resolved cross-locale across all available UIGF dictionaries when rawLang is unknown but name matches uniquely to one canonical ID.
  uigfDictionaryCrossLocaleUnique,

  /// Resolved through local historical catalog from character/weapon name or alias.
  catalogNameFallback,

  /// Could not be resolved definitively with available reference data.
  unknown;

  String get displayName {
    switch (this) {
      case IdentityResolutionSource.api:
        return 'Official HoYoverse API';
      case IdentityResolutionSource.uigfDictionary:
        return 'UIGF Dictionary (Source Locale)';
      case IdentityResolutionSource.uigfDictionaryCrossLocaleUnique:
        return 'UIGF Dictionary (Cross-Locale Unique)';
      case IdentityResolutionSource.catalogNameFallback:
        return 'Historical Catalog Baseline';
      case IdentityResolutionSource.unknown:
        return 'Unknown';
    }
  }
}

class ResolvedWishIdentity {
  /// The raw item ID from HoYoverse API (often null or empty in getGachaLog).
  final String? rawItemId;

  /// The canonical Genshin Impact item ID (e.g. '10000087' for Neuvillette).
  final String? canonicalItemId;

  /// Canonical English or resolved display name.
  final String canonicalName;

  /// Provenance of the identity classification.
  final IdentityResolutionSource resolutionSource;

  /// High-level resolution status.
  final IdentityResolutionState state;

  /// Version of the reference catalog or resolver used to resolve this identity.
  final int catalogVersion;

  /// Provider source identifier (e.g. 'uigf-dict:es').
  final String? dictionarySource;

  /// SHA-256 checksum of the dictionary file used during resolution.
  final String? dictionaryHash;

  /// UTC timestamp of when resolution occurred.
  final DateTime? resolvedAt;

  const ResolvedWishIdentity({
    this.rawItemId,
    this.canonicalItemId,
    required this.canonicalName,
    required this.resolutionSource,
    this.state = IdentityResolutionState.resolved,
    required this.catalogVersion,
    this.dictionarySource,
    this.dictionaryHash,
    this.resolvedAt,
  });

  bool get isFromApi => resolutionSource == IdentityResolutionSource.api;
  bool get isFromDictionary =>
      resolutionSource == IdentityResolutionSource.uigfDictionary ||
      resolutionSource ==
          IdentityResolutionSource.uigfDictionaryCrossLocaleUnique;
  bool get isFromCrossLocaleDictionary =>
      resolutionSource ==
      IdentityResolutionSource.uigfDictionaryCrossLocaleUnique;
  bool get isCatalogFallback =>
      resolutionSource == IdentityResolutionSource.catalogNameFallback;
  bool get isUnknown => resolutionSource == IdentityResolutionSource.unknown;
  bool get isIncompleteCoverage =>
      state == IdentityResolutionState.incompleteReferenceCoverage;

  bool get isResolved =>
      canonicalItemId != null &&
      state == IdentityResolutionState.resolved &&
      !isUnknown;

  @override
  String toString() =>
      'ResolvedWishIdentity(raw: $rawItemId, canonical: $canonicalItemId, name: $canonicalName, source: ${resolutionSource.name}, state: ${state.name}, v: $catalogVersion)';
}
