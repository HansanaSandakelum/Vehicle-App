import '../../../../core/network/api_exception.dart';
import '../../../../core/network/token_refresher.dart';
import '../../../../core/utils/json_parsers.dart';
import 'driver.dart';

/// What a successful login gives us: the tokens + who logged in.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.driver,
    this.refreshToken,
  });

  final String token;

  /// Used to get a new [token] when it expires (POST /auth/refresh).
  final String? refreshToken;
  final Driver driver;

  /// The VMS server wraps the result: {"status":"success","data":{...}}.
  /// The doc only says "tokens and user details", so this accepts:
  ///   {"accessToken": "...", "refreshToken": "...", "user": {...}}
  ///   {"tokens": {"accessToken": "...", "refreshToken": "..."}, "user": {...}}
  ///   {"token" | "access_token": "...", "user" | "driver": {...}}
  factory AuthSession.fromJson(dynamic body) {
    final data = Json.unwrap(body);
    if (data is! Map) {
      throw const ApiException('Unexpected login response from the server.');
    }
    final tokens = TokenPair.fromBody(data);
    if (tokens == null) {
      throw const ApiException('Login succeeded but no token was returned.');
    }
    final user = data['user'] ?? data['driver'];
    return AuthSession(
      token: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      driver: Driver.fromJson(
        user is Map ? Map<String, dynamic>.from(user) : const {},
      ),
    );
  }
}
