import 'dart:collection';

/// Normalizes raw remote item ID representations (JSON numbers or digit strings)
/// to a canonical String representation.
///
/// Throws [FormatException] if the ID is not a positive numeric value.
String normalizeItemId(Object? value) {
  if (value is int) {
    if (value > 0) return value.toString();
    throw FormatException('Reference item ID must be positive: $value');
  }
  if (value is num) {
    final intVal = value.toInt();
    if (intVal > 0 && intVal == value) return intVal.toString();
    throw FormatException('Reference item ID must be an integer: $value');
  }
  if (value is String) {
    final trimmed = value.trim();
    if (RegExp(r'^\d+$').hasMatch(trimmed) && trimmed != '0') {
      return trimmed;
    }
    throw FormatException('Invalid reference item ID string: "$value"');
  }
  throw FormatException(
    'Unsupported item ID type (${value.runtimeType}): $value',
  );
}

/// Maps common Latin/European decomposed combining marks to precomposed NFC Unicode.
String toNfc(String s) {
  const combiningToPrecomposed = {
    'a\u0300': 'à',
    'a\u0301': 'á',
    'a\u0302': 'â',
    'a\u0303': 'ã',
    'a\u0308': 'ä',
    'a\u030A': 'å',
    'e\u0300': 'è',
    'e\u0301': 'é',
    'e\u0302': 'ê',
    'e\u0308': 'ë',
    'i\u0300': 'ì',
    'i\u0301': 'í',
    'i\u0302': 'î',
    'i\u0308': 'ï',
    'o\u0300': 'ò',
    'o\u0301': 'ó',
    'o\u0302': 'ô',
    'o\u0303': 'õ',
    'o\u0308': 'ö',
    'u\u0300': 'ù',
    'u\u0301': 'ú',
    'u\u0302': 'û',
    'u\u0308': 'ü',
    'y\u0301': 'ý',
    'y\u0308': 'ÿ',
    'n\u0303': 'ñ',
    'c\u0327': 'ç',
    'A\u0300': 'À',
    'A\u0301': 'Á',
    'A\u0302': 'Â',
    'A\u0303': 'Ã',
    'A\u0308': 'Ä',
    'A\u030A': 'Å',
    'E\u0300': 'È',
    'E\u0301': 'É',
    'E\u0302': 'Ê',
    'E\u0308': 'Ë',
    'I\u0300': 'Ì',
    'I\u0301': 'Í',
    'I\u0302': 'Î',
    'I\u0308': 'Ï',
    'O\u0300': 'Ò',
    'O\u0301': 'Ó',
    'O\u0302': 'Ô',
    'O\u0303': 'Õ',
    'O\u0308': 'Ö',
    'U\u0300': 'Ù',
    'U\u0301': 'Ú',
    'U\u0302': 'Û',
    'U\u0308': 'Ü',
    'Y\u0301': 'Ý',
    'N\u0303': 'Ñ',
    'C\u0327': 'Ç',
  };

  var res = s;
  combiningToPrecomposed.forEach((decomposed, precomposed) {
    if (res.contains(decomposed)) {
      res = res.replaceAll(decomposed, precomposed);
    }
  });
  return res;
}

/// Normalizes a string using Unicode NFC (canonical composition) and case folding
/// for accent-tolerant exact matches without fuzzy guessing.
String normalizeLookupKey(String input) {
  return toNfc(input).trim().toLowerCase();
}

/// Result of looking up an item name in a [UigfDictionary].
sealed class IdentityLookupResult {
  const IdentityLookupResult();

  const factory IdentityLookupResult.resolved(String canonicalItemId) =
      ResolvedLookupResult;
  const factory IdentityLookupResult.ambiguous(List<String> candidateIds) =
      AmbiguousLookupResult;
  const factory IdentityLookupResult.notFound() = NotFoundLookupResult;

  bool get isResolved => this is ResolvedLookupResult;
  bool get isAmbiguous => this is AmbiguousLookupResult;
  bool get isNotFound => this is NotFoundLookupResult;

  String? get canonicalItemIdOrNull => switch (this) {
    ResolvedLookupResult(:final canonicalItemId) => canonicalItemId,
    _ => null,
  };
}

class ResolvedLookupResult extends IdentityLookupResult {
  final String canonicalItemId;
  const ResolvedLookupResult(this.canonicalItemId);

  @override
  String toString() => 'IdentityLookupResult.resolved($canonicalItemId)';
}

class AmbiguousLookupResult extends IdentityLookupResult {
  final List<String> candidateIds;
  const AmbiguousLookupResult(this.candidateIds);

  @override
  String toString() => 'IdentityLookupResult.ambiguous($candidateIds)';
}

class NotFoundLookupResult extends IdentityLookupResult {
  const NotFoundLookupResult();

  @override
  String toString() => 'IdentityLookupResult.notFound()';
}

/// In-memory bidirectional dictionary index for a single language from UIGF-API.
///
/// Preserves exact localized strings and provides bidirectional lookup
/// between localized names and canonical Item IDs.
class UigfDictionary {
  final String lang;
  final String? sha256;
  final DateTime? fetchedAt;

  final Map<String, String> _exactNameToId;
  final Map<String, String> _normalizedKeyToId;
  final Set<String> _ambiguousNormalizedKeys;
  final Map<String, List<String>> _idToNames;

  UigfDictionary._({
    required this.lang,
    this.sha256,
    this.fetchedAt,
    required Map<String, String> exactNameToId,
    required Map<String, String> normalizedKeyToId,
    required Set<String> ambiguousNormalizedKeys,
    required Map<String, List<String>> idToNames,
  }) : _exactNameToId = UnmodifiableMapView(exactNameToId),
       _normalizedKeyToId = UnmodifiableMapView(normalizedKeyToId),
       _ambiguousNormalizedKeys = UnmodifiableSetView(ambiguousNormalizedKeys),
       _idToNames = UnmodifiableMapView(idToNames);

  /// Builds a [UigfDictionary] from a raw UIGF-API JSON map.
  ///
  /// Defensively accepts numeric IDs or digit strings as values.
  factory UigfDictionary.fromJson(
    String lang,
    Map<String, dynamic> jsonMap, {
    String? sha256,
    DateTime? fetchedAt,
  }) {
    final exactMap = <String, String>{};
    final normalizedMap = <String, String>{};
    final ambiguousKeys = <String>{};
    final reverseMap = <String, List<String>>{};

    for (final entry in jsonMap.entries) {
      final rawName = entry.key;
      final rawValue = entry.value;

      final String canonicalId;
      try {
        canonicalId = normalizeItemId(rawValue);
      } catch (_) {
        // Skip malformed individual entries without corrupting entire dictionary
        continue;
      }

      // 1. Exact string index
      exactMap[rawName] = canonicalId;

      // 2. Normalized key index
      final normKey = normalizeLookupKey(rawName);
      if (normalizedMap.containsKey(normKey)) {
        if (normalizedMap[normKey] != canonicalId) {
          // Collision: multiple different canonical IDs share the same normalized key
          ambiguousKeys.add(normKey);
        }
      } else {
        normalizedMap[normKey] = canonicalId;
      }

      // 3. Reverse index
      reverseMap.putIfAbsent(canonicalId, () => []).add(rawName);
    }

    return UigfDictionary._(
      lang: lang,
      sha256: sha256,
      fetchedAt: fetchedAt,
      exactNameToId: exactMap,
      normalizedKeyToId: normalizedMap,
      ambiguousNormalizedKeys: ambiguousKeys,
      idToNames: reverseMap,
    );
  }

  /// Total number of distinct name-to-ID mappings.
  int get count => _exactNameToId.length;

  /// Unmodifiable view of exact name to canonical ID map.
  Map<String, String> get exactNameToId => _exactNameToId;

  /// Unmodifiable view of normalized key to canonical ID map.
  Map<String, String> get normalizedKeyToId => _normalizedKeyToId;

  /// Looks up an item name with strict matching precedence:
  /// 1. Exact original string
  /// 2. Trimmed exact string
  /// 3. Normalized key (Unicode/case folded)
  ///
  /// Returns [IdentityLookupResult.resolved], [IdentityLookupResult.ambiguous],
  /// or [IdentityLookupResult.notFound].
  IdentityLookupResult lookupDetailed(String name) {
    final normKey = normalizeLookupKey(name);

    // If multiple conflicting IDs share this normalized representation, treat as ambiguous
    if (_ambiguousNormalizedKeys.contains(normKey)) {
      final candidates = _exactNameToId.entries
          .where((e) => normalizeLookupKey(e.key) == normKey)
          .map((e) => e.value)
          .toSet()
          .toList();
      return IdentityLookupResult.ambiguous(candidates);
    }

    // 1. Exact original match
    final exact = _exactNameToId[name];
    if (exact != null) {
      return IdentityLookupResult.resolved(exact);
    }

    // 2. Trimmed exact match
    final trimmed = name.trim();
    if (trimmed != name) {
      final trimmedMatch = _exactNameToId[trimmed];
      if (trimmedMatch != null) {
        return IdentityLookupResult.resolved(trimmedMatch);
      }
    }

    final normMatch = _normalizedKeyToId[normKey];
    if (normMatch != null) {
      return IdentityLookupResult.resolved(normMatch);
    }

    return const IdentityLookupResult.notFound();
  }

  /// Convenience lookup returning canonical ID if resolved uniquely, or null otherwise.
  String? lookup(String name) => lookupDetailed(name).canonicalItemIdOrNull;

  /// Returns all localized names registered for a given canonical item ID in this language.
  List<String> getNamesForId(String itemId) {
    return _idToNames[itemId] ?? const [];
  }
}
