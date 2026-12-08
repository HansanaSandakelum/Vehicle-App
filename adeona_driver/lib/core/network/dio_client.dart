import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../config/app_config.dart';
import '../storage/session_storage.dart';
import 'auth_interceptor.dart';
import 'token_refresher.dart';

/// ONE shared Dio (HTTP client) for the whole app.
/// Repositories get it with `ref.read(dioProvider)`.
/// (In mock mode it is simply never used.)
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      headers: {'Accept': 'application/json'},
    ),
  );

  final storage = ref.read(sessionStorageProvider);
  dio.interceptors.add(
    AuthInterceptor(
      sessionStorage: storage,
      tokenRefresher: TokenRefresher(storage),
      retry: dio.fetch,
      // 401 and the token can't be refreshed → clear session → router
      // sends the user to the login screen.
      onUnauthorized: () =>
          ref.read(authProvider.notifier).logoutBecauseSessionExpired(),
    ),
  );

  // Prints requests/responses in the debug console (never in release builds).
  // requestHeader is false so the token is NOT printed.
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }

  return dio;
});
