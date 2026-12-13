import 'dart:convert';
import 'dart:typed_data';

import '../../../platform/windows/filesystem/shared_file_reader.dart';
import '../../../domain/games/hoyo_game_profile.dart';
import '../../../domain/models/wish_auth_context.dart';

class WishUrlNotFoundException implements Exception {
  final String message;
  const WishUrlNotFoundException([
    this.message = 'No valid Wish History URL found in cache.\nPlease open Genshin Impact, open the Wish menu, open Wish History, then try again.',
  ]);

  @override
  String toString() => message;
}

class WishUrlExtractor {
  WishUrlExtractor._();

  // HoYoverse gacha endpoints used by the in-game Wish History WebView
  static const String _globalEndpoint =
      'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog';
  static const String _chinaEndpoint =
      'https://public-operation-hk4e.mihoyo.com/gacha_info/api/getGachaLog';

  static const Set<String> _trustedExactHosts = {
    'public-operation-hk4e-sg.hoyoverse.com',
    'public-operation-hk4e.mihoyo.com',
    'gs.hoyoverse.com',
    'webstatic.mihoyo.com',
    'webstatic-sea.hoyoverse.com',
    'webstatic-sea.mihoyo.com',
  };

  /// Extracts the active ephemeral WishAuthContext from the `data_2` file at [data2Path].
  static Future<WishAuthContext> extractFromCacheFile(
    String data2Path, {
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) async {
    final bytes = await SharedFileReader.readFile(data2Path);
    return extractFromBytes(bytes, profile: profile);
  }

  /// Returns distinct official auth contexts in reverse physical occurrence
  /// order. Chromium may retain several generations and neither file mtime nor
  /// the URL timestamp proves credential validity; callers must validate them
  /// against the official endpoint without persisting the authkeys.
  static Future<List<WishAuthContext>> extractCandidatesFromCacheFile(
    String data2Path, {
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) async {
    final bytes = await SharedFileReader.readFile(data2Path);
    return extractCandidatesFromBytes(bytes, profile: profile);
  }

  /// Extracts WishAuthContext from raw cache bytes
  static WishAuthContext extractFromBytes(
    Uint8List bytes, {
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) {
    return extractCandidatesFromBytes(bytes, profile: profile).first;
  }

  static List<WishAuthContext> extractCandidatesFromBytes(
    Uint8List bytes, {
    HoyoGameProfile profile = HoyoGameProfile.genshin,
  }) {
    // Latin-1 maps 0x00-0xFF 1-to-1 without UTF-8 decode failures on binary data
    final text = latin1.decode(bytes, allowInvalid: true);

    final matches = _findGachaUrls(text, profile);
    if (matches.isEmpty) {
      throw const WishUrlNotFoundException();
    }

    final seenAuthkeys = <String>{};
    final candidates = <WishAuthContext>[];
    for (final uri in matches.reversed) {
      final authkey = uri.queryParameters['authkey'];
      if (authkey == null || !seenAuthkeys.add(authkey)) continue;
      candidates.add(_toAuthContext(uri, profile));
    }
    return candidates;
  }

  static List<Uri> _findGachaUrls(String text, HoyoGameProfile profile) {
    final candidateUrls = <Uri>[];
    // Strictly match https scheme
    final urlRegex = RegExp(r'https://[^\s\x00-\x1F"<>]+');

    for (final match in urlRegex.allMatches(text)) {
      final raw = match.group(0);
      if (raw == null || !raw.contains('authkey=')) continue;

      try {
        final cleanUrl = _cleanUrlString(raw);
        final uri = Uri.parse(cleanUrl);

        if (!_isValidGachaUri(uri, profile)) {
          continue;
        }

        candidateUrls.add(uri);
      } catch (_) {
        // Skip malformed entries without leaking sensitive data
      }
    }

    return candidateUrls;
  }

  static bool _isValidGachaUri(Uri uri, HoyoGameProfile profile) {
    // 1. Strict HTTPS scheme
    if (uri.scheme != 'https') return false;

    // 2. Strict Port: default (no port) or explicitly 443
    if (uri.hasPort && uri.port != 443) return false;

    // 3. Trusted domain whitelist / suffix validation
    final host = uri.host.toLowerCase();
    final isTrustedHost =
        profile.allowedApiHosts.contains(host) ||
        (profile.gameId == HoyoGameProfile.genshin.gameId &&
            _trustedExactHosts.contains(host));
    if (!isTrustedHost) return false;

    // 4. Must contain non-empty authkey
    final authkey = uri.queryParameters['authkey'];
    if (authkey == null || authkey.isEmpty) return false;

    // 5. Validated path:
    // Either a direct API endpoint or a known official gacha webview page
    final path = uri.path.toLowerCase();
    final isDirectApi = profile.allowedApiMethods.any(
      (method) => path.endsWith('/$method') || path.contains('/$method?'),
    );
    final isKnownWebview =
        profile.gameId == HoyoGameProfile.genshin.gameId &&
        (path.contains('/e20190909gacha') ||
            uri.queryParameters['auth_appid'] == 'webview_gacha') &&
        path.endsWith('/index.html');

    return isDirectApi || isKnownWebview;
  }

  static String _cleanUrlString(String raw) {
    var clean = raw;
    final endIdx = clean.indexOf(RegExp(r'[\s\x00-\x1F"<>]'));
    if (endIdx != -1) {
      clean = clean.substring(0, endIdx);
    }
    while (clean.isNotEmpty &&
        (clean.endsWith('&') ||
            clean.endsWith('#') ||
            clean.endsWith(';') ||
            clean.endsWith("'") ||
            clean.endsWith('"') ||
            clean.endsWith(')') ||
            clean.endsWith('\\') ||
            clean.endsWith(','))) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  static WishAuthContext _toAuthContext(Uri uri, HoyoGameProfile profile) {
    final params = Map<String, String>.from(uri.queryParameters);
    final authkey = params['authkey'] ?? '';
    final gameBiz = params['game_biz'] ?? profile.defaultGameBiz;
    final isChina =
        gameBiz.toLowerCase().contains('cn') ||
        uri.host.toLowerCase().contains('mihoyo.com');

    // Direct API URLs keep the exact official endpoint discovered in cache,
    // including Star Rail's getLdGachaLog variant. Genshin webview URLs are
    // normalized to its known API endpoint.
    final lowerPath = uri.path.toLowerCase();
    final isDirectApi = profile.allowedApiMethods.any(
      (method) => lowerPath.endsWith('/$method'),
    );
    final endpoint = isDirectApi
        ? Uri(
            scheme: uri.scheme,
            host: uri.host,
            port: uri.hasPort ? uri.port : null,
            path: uri.path,
          ).toString()
        : (isChina ? _chinaEndpoint : _globalEndpoint);

    return WishAuthContext(
      apiBaseUrl: endpoint,
      authkey: authkey,
      authkeyVer: params['authkey_ver'] ?? '1',
      signType: params['sign_type'] ?? '2',
      gameBiz: gameBiz,
      lang: params['lang'] ?? 'en',
      additionalParams: params,
      poolParameter: profile.poolParameter,
      poolApiMethods: profile.poolApiMethods,
    );
  }
}
