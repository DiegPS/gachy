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

  WishAuthContext({
    required this.apiBaseUrl,
    required this.authkey,
    this.authkeyVer = '1',
    this.signType = '2',
    this.gameBiz = 'hk4e_global',
    this.lang = 'en',
    DateTime? extractedAt,
    this.additionalParams = const {},
  }) : extractedAt = extractedAt ?? DateTime.now();

  /// Builds the full URI for querying a specific banner and page via the
  /// HoYoverse gacha endpoint used by the in-game Wish History WebView.
  Uri buildGachaUri({
    required String gachaType,
    required String endId,
    int size = 20,
    int page = 1,
  }) {
    final params = <String, String>{
      if (additionalParams.containsKey('win_mode'))
        'win_mode': additionalParams['win_mode']!,
      'authkey_ver': authkeyVer,
      'sign_type': signType,
      'auth_appid': additionalParams['auth_appid'] ?? 'webview_gacha',
      if (additionalParams.containsKey('init_type'))
        'init_type': additionalParams['init_type']!,
      if (additionalParams.containsKey('gacha_id'))
        'gacha_id': additionalParams['gacha_id']!,
      if (additionalParams.containsKey('timestamp'))
        'timestamp': additionalParams['timestamp']!,
      'lang': lang,
      if (additionalParams.containsKey('device_type'))
        'device_type': additionalParams['device_type']!,
      if (additionalParams.containsKey('game_version'))
        'game_version': additionalParams['game_version']!,
      if (additionalParams.containsKey('region'))
        'region': additionalParams['region']!,
      'authkey': authkey,
      'game_biz': gameBiz,
      'gacha_type': gachaType,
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

    return Uri.parse('$apiBaseUrl?$query');
  }

  @override
  String toString() =>
      'WishAuthContext(apiBaseUrl: $apiBaseUrl, gameBiz: $gameBiz, lang: $lang, extractedAt: $extractedAt, authkey: [REDACTED])';
}
