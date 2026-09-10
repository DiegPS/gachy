import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../domain/models/wish_auth_context.dart';
import 'log_sanitizer.dart';

class AuthkeyExpiredException implements Exception {
  final String message;
  const AuthkeyExpiredException([
    this.message = 'Your Wish History link has expired.\nPlease open Genshin Impact, open Wish History again to refresh it, then retry.',
  ]);

  @override
  String toString() => message;
}

class AuthkeyInvalidException implements Exception {
  final String message;
  const AuthkeyInvalidException([
    this.message = 'The Wish History link is invalid.\nPlease open Genshin Impact, open Wish History again, then retry.',
  ]);

  @override
  String toString() => message;
}

class ImportNetworkException implements Exception {
  final String message;
  final Object? cause;
  const ImportNetworkException(this.message, {this.cause});

  @override
  String toString() => 'ImportNetworkException: $message';
}

class GachaApiException implements Exception {
  final int retcode;
  final String message;
  const GachaApiException({required this.retcode, required this.message});

  @override
  String toString() => 'GachaApiException (retcode $retcode): $message';
}

class GachaLogClient {
  final http.Client _httpClient;
  final bool _ownsClient;
  final Duration requestDelay;
  final Duration retryDelay;

  GachaLogClient({
    http.Client? httpClient,
    this.requestDelay = const Duration(milliseconds: 600),
    this.retryDelay = const Duration(milliseconds: 2000),
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null;

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  /// Fetches a single page of wishes for [gachaType] starting after [endId].
  Future<List<Map<String, dynamic>>> fetchPage({
    required WishAuthContext authContext,
    required String gachaType,
    required String endId,
    int size = 20,
    int page = 1,
    int maxRetries = 3,
  }) async {
    final uri = authContext.buildGachaUri(
      gachaType: gachaType,
      endId: endId,
      size: size,
      page: page,
    );

    int attempts = 0;
    while (true) {
      attempts++;
      http.Response response;

      try {
        response = await _httpClient
            .get(uri)
            .timeout(const Duration(seconds: 15));
      } on SocketException catch (e) {
        throw ImportNetworkException(
          'Could not reach HoYoverse gacha servers. Please check your internet connection.',
          cause: e,
        );
      } on TimeoutException catch (e) {
        throw ImportNetworkException(
          'Connection to HoYoverse timed out. Please try again.',
          cause: e,
        );
      } catch (e) {
        throw ImportNetworkException(
          LogSanitizer.sanitize('Network request failed: $e'),
          cause: e,
        );
      }

      if (response.statusCode != 200) {
        throw ImportNetworkException(
          'HoYoverse returned HTTP status ${response.statusCode}',
        );
      }

      Map<String, dynamic> jsonBody;
      try {
        jsonBody = json.decode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw ImportNetworkException(
          'Invalid JSON received from HoYoverse gacha endpoint used by the in-game Wish History WebView',
        );
      }

      final retcode = jsonBody['retcode'] as int? ?? -999;
      final message = jsonBody['message'] as String? ?? '';

      if (retcode == 0) {
        final data = jsonBody['data'] as Map<String, dynamic>?;
        if (data == null) return const [];
        final list = data['list'] as List<dynamic>?;
        if (list == null) return const [];
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }

      final normalizedMessage = message.toLowerCase().trim();
      final explicitlyExpired =
          normalizedMessage.contains('authkey timeout') ||
          normalizedMessage.contains('authkey expired') ||
          (normalizedMessage.contains('authkey') &&
              (normalizedMessage.contains('过期') ||
                  normalizedMessage.contains('失效')));
      if (explicitlyExpired) {
        throw const AuthkeyExpiredException();
      }

      if (retcode == -100) {
        throw const AuthkeyInvalidException();
      }

      if (retcode == -101) {
        throw GachaApiException(
          retcode: retcode,
          message: normalizedMessage.isEmpty
              ? 'HoYoverse rejected one or more request parameters.'
              : LogSanitizer.sanitize(message),
        );
      }

      if (retcode == -110) {
        // Rate limit hit: "visit too frequently"
        if (attempts <= maxRetries) {
          await Future.delayed(retryDelay);
          continue;
        }
        throw GachaApiException(
          retcode: retcode,
          message: 'HoYoverse rate limit exceeded after $attempts attempts.',
        );
      }

      // Any other API error
      final safeMessage = LogSanitizer.sanitize(message);
      throw GachaApiException(retcode: retcode, message: safeMessage);
    }
  }
}
