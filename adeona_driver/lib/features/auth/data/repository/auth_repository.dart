import '../models/auth_session.dart';

/// The "contract" for authentication. Screens and providers only know this
/// interface, so we can swap the MOCK version for the REAL API version
/// without changing any UI code (see auth_repository_provider.dart).
abstract interface class AuthRepository {
  /// [login] is the email OR username the driver typed.
  /// Throws ApiException with a readable message on failure.
  Future<AuthSession> login({required String login, required String password});

  /// Tells the server we're logging out (if supported). Never throws.
  Future<void> logout();
}
