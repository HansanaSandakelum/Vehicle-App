import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_endpoints.dart';
import '../config/app_config.dart';
import '../storage/session_storage.dart';
import '../utils/json_parsers.dart';

/// An access token + (optional) refresh token, read from a login or
/// refresh response.
class TokenPair {
  const TokenPair({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;

  /// The VMS server wraps results in {"status":"success","data":{...}}.
  /// Accepts tokens at the top of "data" or nested in "data.tokens", with
  /// camelCase or snake_case keys. Returns null when there is no token.
  static TokenPair? fromBody(dynamic body) {
    final data = Json.unwrap(body);
    if (data is! Map) return null;
    final tokens = data['tokens'] is Map ? data['tokens'] as Map : data;
    final access =
        Json.str(tokens['accessToken']) ??
        Json.str(tokens['access_token']) ??
        Json.str(tokens['token']);
    if (access == null) return null;
    return TokenPair(
      accessToken: access,
      refreshToken:
          Json.str(tokens['refreshToken']) ?? Json.str(tokens['refresh_token']),
    );
  }
}

/// Gets a new access token with POST /auth/refresh {refreshToken}, so the
/// driver is NOT logged out when the short-lived access token expires.
///
/// Works in the app AND in the background GPS isolate (it only needs
/// [SessionStorage]). Several requests failing with 401 at the same time
/// share ONE refresh call.
class TokenRefresher {
  TokenRefresher(this._storage, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: {'Accept': 'application/json'},
            ),
          );

  final SessionStorage _storage;
  final Dio _dio; // a plain Dio: no auth interceptor, so no loops
  Future<String?>? _inFlight;

  /// The new access token, or null if refreshing is not possible (no
  /// refresh token saved, or the server refused it: log in again).
  Future<String?> refresh() => _inFlight ??= _doRefresh().whenComplete(() {
    _inFlight = null;
  });

  Future<String?> _doRefresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final pair = TokenPair.fromBody(res.data);
      if (pair == null) return null;
      await _storage.saveTokens(
        accessToken: pair.accessToken,
        // Some servers rotate the refresh token, some keep the old one.
        refreshToken: pair.refreshToken ?? refreshToken,
      );
      return pair.accessToken;
    } on DioException catch (e) {
      if (kDebugMode) debugPrint('Token refresh failed: ${e.message}');
      return null;
    }
  }
}
