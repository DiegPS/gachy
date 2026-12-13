/// Ephemeral gacha authentication context extracted from local cache.
/// Security guarantees:
/// - Never persisted to SQLite or disk
/// - Never logged to console, diagnostics, or crash reports
/// - Never placed in Riverpod UI state
/// - Never copied to clipboard
/// - Scoped strictly to the active import operation
/// - References discarded immediately after operation finishes
class WishAuthContext {
  final String apiBaseUrl;
  final String authkey;
  final String authkeyVer;
  final String signType;
  final String gameBiz;
  final String lang;
  final DateTime extractedAt;
  final Map<String, String> additionalParams;

  /// Query parameter that selects the pool for this game.
  final String poolParameter;

  /// Pools that must be requested through a method other than `getGachaLog`.
  final Map<String, String> poolApiMethods;

  WishAuthContext({
    required this.apiBaseUrl,
    required this.authkey,
    this.authkeyVer = '1',
    this.signType = '2',
    this.gameBiz = 'hk4e_global',
    this.lang = 'en',
    DateTime? extractedAt,
    this.additionalParams = const {},
    this.poolParameter = 'gacha_type',
    this.poolApiMethods = const {},
  }) : extractedAt = extractedAt ?? DateTime.now();

  /// Builds the full URI for querying a specific banner and page via the
  /// HoYoverse gacha endpoint used by the in-game Wish History WebView.
  Uri buildGachaUri({
    required String gachaType,
    required String endId,
    int size = 20,
    int page = 1,
  }) {
    // Keep every parameter issued by the trusted official WebView. HSR and
    // ZZZ periodically add protocol fields (for example region_short or
    // plat_type); silently dropping one can make a valid session look expired.
    // Pagination and credential fields are overwritten below by typed values.
    final params = <String, String>{
      ...additionalParams,
      'authkey_ver': authkeyVer,
      'sign_type': signType,
      'auth_appid': additionalParams['auth_appid'] ?? 'webview_gacha',
      'lang': lang,
      'authkey': authkey,
      'game_biz': gameBiz,
      poolParameter: gachaType,
      'page': page.toString(),
      'size': size.toString(),
      'end_id': endId,
    };

    final query = params.entries
        .map((e) {
          final key = Uri.encodeQueryComponent(e.key);
          final value = Uri.encodeQueryComponent(e.value);
          return '$key=$value';
        })
        .join('&');

    return Uri.parse('${_endpointFor(gachaType)}?$query');
  }

  /// The cached URL belongs to whichever tab the player opened last, so its
  /// method cannot be reused blindly for pools served by a different one.
  String _endpointFor(String gachaType) {
    if (poolApiMethods.isEmpty) return apiBaseUrl;
    final method = poolApiMethods[gachaType] ?? 'getGachaLog';
    return apiBaseUrl.replaceFirst(RegExp(r'[^/]+$'), method);
  }

  @override
  String toString() =>
      'WishAuthContext(apiBaseUrl: $apiBaseUrl, gameBiz: $gameBiz, lang: $lang, extractedAt: $extractedAt, authkey: [REDACTED])';
}
