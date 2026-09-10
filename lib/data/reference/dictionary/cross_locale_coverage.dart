import 'uigf_dictionary_locale_mapper.dart';

/// Explicit reference coverage metadata tracking loaded vs required UIGF dictionary locales.
///
/// Under Phase 5.5 rules, cross-locale unique resolution ([IdentityResolutionSource.uigfDictionaryCrossLocaleUnique])
/// can ONLY be asserted when [isComplete] is true (all 13 supported UIGF dictionary locales are verified).
class CrossLocaleCoverage {
  final Set<String> loadedLocales;
  final Set<String> requiredLocales;

  CrossLocaleCoverage({
    required Iterable<String> loadedLocales,
    Iterable<String>? requiredLocales,
  }) : loadedLocales = Set.unmodifiable(
         loadedLocales
             .map((l) => l.trim().toLowerCase())
             .where((l) => l.isNotEmpty),
       ),
       requiredLocales = Set.unmodifiable(
         (requiredLocales ??
                 UigfDictionaryLocaleMapper.supportedDictionaryLanguages)
             .map((l) => l.trim().toLowerCase()),
       );

  /// Empty coverage where no dictionaries are loaded.
  const CrossLocaleCoverage.empty()
    : loadedLocales = const {},
      requiredLocales = UigfDictionaryLocaleMapper.supportedDictionaryLanguages;

  /// Full coverage covering all 13 supported dictionary locales.
  CrossLocaleCoverage.full()
    : loadedLocales = UigfDictionaryLocaleMapper.supportedDictionaryLanguages,
      requiredLocales = UigfDictionaryLocaleMapper.supportedDictionaryLanguages;

  /// True if and only if all required UIGF dictionary locales are loaded and verified.
  bool get isComplete =>
      requiredLocales.isNotEmpty &&
      requiredLocales.every(loadedLocales.contains);

  /// Locales still missing from reference coverage.
  Set<String> get missingLocales => requiredLocales.difference(loadedLocales);

  @override
  String toString() =>
      'CrossLocaleCoverage(isComplete: $isComplete, loaded: [${loadedLocales.join(', ')}], required: [${requiredLocales.join(', ')}])';
}
