import 'package:dio/dio.dart';

import '../storage/session_storage.dart';
import 'token_refresher.dart';

/// An "interceptor" runs on EVERY request/response automatically.
/// This one:
///  1. adds the header `Authorization: Bearer <token>` to each request
///  2. if the server answers 401 (token expired), gets a new token with
///     the refresh token and sends the request again, once
///  3. if that is not possible, calls [onUnauthorized] so the app logs out
///     and shows the login screen.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.sessionStorage,
    required this.onUnauthorized,
    required this.tokenRefresher,
    required this.retry,
  });

  final SessionStorage sessionStorage;
  final Future<void> Function() onUnauthorized;
  final TokenRefresher tokenRefresher;

  /// Sends a request again (normally `dio.fetch`).
  final Future<Response<dynamic>> Function(RequestOptions) retry;

  /// Put `options: Options(extra: {AuthInterceptor.skipAuth: true})` on a
  /// request that must NOT send a token, or must not trigger logout on 401
  /// (the login request: wrong password returns 401 there).
  static const String skipAuth = 'skipAuth';

  /// Marks a request that was already retried after a refresh (no loops).
  static const String _retried = 'authRetried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuth] != true) {
      final token = await sessionStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options); // Continue sending the request.
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final is401 = err.response?.statusCode == 401;
    if (!is401 || request.extra[skipAuth] == true) {
      return handler.next(err);
    }

    if (request.extra[_retried] != true) {
      final newToken = await tokenRefresher.refresh();
      if (newToken != null) {
        try {
          final data = request.data;
          final response = await retry(
            request.copyWith(
              // A multipart body can only be sent once: send a copy.
              data: data is FormData ? data.clone() : data,
              headers: {
                ...request.headers,
                'Authorization': 'Bearer $newToken',
              },
              extra: {...request.extra, _retried: true},
            ),
          );
          return handler.resolve(response);
        } on DioException catch (e) {
          // The retry's own 401 (if any) was handled when it failed.
          return handler.next(e);
        }
      }
    }

    await onUnauthorized();
    handler.next(err); // Pass the error on, so the caller still sees it.
  }
}
