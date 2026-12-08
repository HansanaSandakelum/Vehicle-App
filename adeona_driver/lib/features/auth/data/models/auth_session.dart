import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/json_parsers.dart';
import 'driver.dart';

/// What a successful login gives us: the token + who logged in.
class AuthSession {
  const AuthSession({required this.token, required this.driver});

  final String token;
  final Driver driver;

  /// The VMS server wraps the result: {"status":"success","data":{...}}.
  /// The doc only says "tokens and user details", so this accepts:
  ///   {"accessToken": "...", "user": {...}}
  ///   {"tokens": {"accessToken": "..."}, "user": {...}}
  ///   {"token" | "access_token": "...", "user" | "driver": {...}}
  /// ⚠️ Check the real login response once and remove the extra keys.
  factory AuthSession.fromJson(dynamic body) {
    final data = Json.unwrap(body);
    if (data is! Map) {
      throw const ApiException('Unexpected login response from the server.');
    }
    final tokens = data['tokens'] is Map ? data['tokens'] as Map : data;
    final token =
        Json.str(tokens['accessToken']) ??
        Json.str(tokens['access_token']) ??
        Json.str(tokens['token']);
    if (token == null) {
      throw const ApiException('Login succeeded but no token was returned.');
    }
    final user = data['user'] ?? data['driver'];
    return AuthSession(
      token: token,
      driver: Driver.fromJson(
        user is Map ? Map<String, dynamic>.from(user) : const {},
      ),
    );
  }
}
