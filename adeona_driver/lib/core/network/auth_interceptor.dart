import 'package:dio/dio.dart';

import '../storage/session_storage.dart';

/// An "interceptor" runs on EVERY request/response automatically.
/// This one:
///  1. adds the header `Authorization: Bearer <token>` to each request
///  2. if the server answers 401 (token expired/invalid), calls
///     [onUnauthorized] so the app logs out and shows the login screen.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.sessionStorage, required this.onUnauthorized});

  final SessionStorage sessionStorage;
  final Future<void> Function() onUnauthorized;

  /// Put `options: Options(extra: {AuthInterceptor.skipAuth: true})` on a
  /// request that must NOT send a token, or must not trigger logout on 401
  /// (the login request: wrong password returns 401 there).
  static const String skipAuth = 'skipAuth';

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
    final is401 = err.response?.statusCode == 401;
    final skip = err.requestOptions.extra[skipAuth] == true;
    if (is401 && !skip) {
      await onUnauthorized();
    }
    handler.next(err); // Pass the error on, so the caller still sees it.
  }
}
