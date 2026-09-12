class LogSanitizer {
  LogSanitizer._();

  /// Masks a user identifier by default (e.g. '600123421' -> '600******21').
  /// Ensures diagnostic logs, walkthroughs, and automated test reports do not leak user identifiers.
  static String maskUid(String? uid) {
    if (uid == null || uid.isEmpty) return '***';
    if (uid.contains('******')) return uid;
    if (uid.length <= 4) return '*' * uid.length;
    final prefixLen = uid.length >= 7 ? 3 : 1;
    final suffixLen = uid.length >= 7 ? 2 : 1;
    final prefix = uid.substring(0, prefixLen);
    final suffix = uid.substring(uid.length - suffixLen);
    return '$prefix******$suffix';
  }

  /// Sanitizes a URL by stripping all query parameters and replacing with [QUERY_REDACTED]
  static String sanitizeUrl(String url) {
    try {
      final uri = Uri.parse(url.trim());
      if (!uri.hasScheme || uri.host.isEmpty) {
        return '[REDACTED_INVALID_URL]';
      }
      return '${uri.scheme}://${uri.host}${uri.path}?[QUERY_REDACTED]';
    } catch (_) {
      return '[REDACTED_INVALID_URL]';
    }
  }

  /// Sanitizes text by redacting any occurrence of authkey query parameter or value
  static String sanitizeAuthkey(String text) {
    return text.replaceAll(RegExp(r'authkey=[^&\s"<>]+'), 'authkey=[REDACTED]');
  }

  /// Sanitizes occurrences of UIDs in text (e.g. "UID 600654321" -> "UID 600******21",
  /// `{"uid": "600654321"}` -> `{"uid": "600******21"}`).
  static String sanitizeUid(String text) {
    // 1. Match key-value pairs with optional quotes around key and value
    var result = text.replaceAllMapped(
      RegExp(
        r'''(["']?(?:uid|user_id|account_id|target_uid|player_id)["']?[:\s=]+)(["']?)(\d{6,11})(["']?)''',
        caseSensitive: false,
      ),
      (m) {
        final prefix = m.group(1)!;
        final quoteOpen = m.group(2) ?? '';
        final uidDigits = m.group(3)!;
        final quoteClose = m.group(4) ?? '';
        return '$prefix$quoteOpen${maskUid(uidDigits)}$quoteClose';
      },
    );

    // 2. Match natural language prefixes like "User 600654321" or "Account 600654321"
    result = result.replaceAllMapped(
      RegExp(
        r'''(\b(?:user|account|player|target)\s+)(["']?)(\d{6,11})(["']?)''',
        caseSensitive: false,
      ),
      (m) {
        final prefix = m.group(1)!;
        final quoteOpen = m.group(2) ?? '';
        final uidDigits = m.group(3)!;
        final quoteClose = m.group(4) ?? '';
        return '$prefix$quoteOpen${maskUid(uidDigits)}$quoteClose';
      },
    );

    // 3. Match internal account IDs like "acc_600654321"
    result = result.replaceAllMapped(
      RegExp(r'(acc_(?:[a-z_]+_)?)(\d{6,11})', caseSensitive: false),
      (m) {
        final prefix = m.group(1)!;
        final uidDigits = m.group(2)!;
        return '$prefix${maskUid(uidDigits)}';
      },
    );
    return result;
  }

  /// Comprehensive sanitizer for error messages or log lines (redacts authkey, URLs, and masks UIDs)
  static String sanitize(String text) {
    var result = sanitizeAuthkey(text);
    // Also sanitize any full gacha URLs embedded in text
    result = result.replaceAllMapped(
      RegExp(r'https?://[^\s"<>]+\?[^\s"<>]+'),
      (match) => sanitizeUrl(match.group(0)!),
    );
    // Mask UID occurrences
    result = sanitizeUid(result);
    return result;
  }
}
