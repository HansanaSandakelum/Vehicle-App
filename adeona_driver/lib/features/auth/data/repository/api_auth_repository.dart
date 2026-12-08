import 'package:dio/dio.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/auth_interceptor.dart';
import '../models/auth_session.dart';
import 'auth_repository.dart';

/// REAL login against your server. Used when AppConfig.useMockData = false.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio);

  final Dio _dio;

  @override
  Future<AuthSession> login({required String login, required String password}) {
    return guardApi(() async {
      try {
        final response = await _dio.post<dynamic>(
          ApiEndpoints.login,
          data: {'username': login, 'password': password},
          // No token yet, and a 401 here means "wrong password", not
          // "session expired", so skip the auth interceptor logic.
          options: Options(extra: {AuthInterceptor.skipAuth: true}),
        );
        return AuthSession.fromJson(response.data);
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (code == 401 || code == 422) {
          throw ApiException(
            'Incorrect username or password. Please try again.',
            type: ApiErrorType.validation,
            statusCode: code,
          );
        }
        rethrow; // guardApi turns other errors into friendly messages
      }
    });
  }

  @override
  Future<void> logout() async {
    // The VMS server has no logout endpoint. The token is deleted on the
    // phone by the auth provider, which is all that is needed.
  }
}
