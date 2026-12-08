import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/session_storage.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../gps/presentation/providers/gps_tracking_provider.dart';
import '../../data/models/driver.dart';
import '../../data/repository/auth_repository_provider.dart';

/// Is the driver logged in?
/// - unknown: app just started, still reading the saved session (Splash)
/// - authenticated: session exists → Home
/// - unauthenticated: no session → Login
enum AuthStatus { unknown, authenticated, unauthenticated }

/// The whole auth state: status + the logged-in driver (if any).
class AuthState {
  const AuthState(this.status, {this.driver});

  final AuthStatus status;
  final Driver? driver;
}

/// A Riverpod "Notifier" holds state and the methods that change it.
/// The router watches [authProvider] and redirects automatically, so
/// screens never need to navigate after login/logout themselves.
class AuthNotifier extends Notifier<AuthState> {
  bool _isLoggingOut = false;

  SessionStorage get _storage => ref.read(sessionStorageProvider);

  @override
  AuthState build() {
    _restoreSession(); // runs in the background
    return const AuthState(AuthStatus.unknown);
  }

  /// At startup: is there a saved token? (Splash screen shows meanwhile.)
  Future<void> _restoreSession() async {
    final results = await Future.wait<Object?>([
      _storage.readToken(),
      _storage.readDriverJson(),
      // Keep the splash visible at least briefly so it doesn't just "flash".
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    final token = results[0] as String?;
    final driverJson = results[1] as Map<String, dynamic>?;

    if (token == null || token.isEmpty) {
      state = const AuthState(AuthStatus.unauthenticated);
      return;
    }
    state = AuthState(
      AuthStatus.authenticated,
      driver: driverJson == null ? null : Driver.fromJson(driverJson),
    );
  }

  /// Throws ApiException (with a friendly message) if login fails.
  Future<void> login({required String login, required String password}) async {
    final session = await ref
        .read(authRepositoryProvider)
        .login(login: login, password: password);
    await _storage.saveSession(
      token: session.token,
      refreshToken: session.refreshToken,
      driverJson: session.driver.toJson(),
    );
    state = AuthState(AuthStatus.authenticated, driver: session.driver);
  }

  /// Normal logout (Profile screen). Also stops GPS sharing.
  Future<void> logout() async {
    _isLoggingOut = true;
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      await _clearSession();
      _isLoggingOut = false;
    }
  }

  /// Called by the Dio interceptor when the server returns 401.
  Future<void> logoutBecauseSessionExpired() async {
    // Ignore if we're already logging out (prevents a loop) or logged out.
    if (_isLoggingOut || state.status != AuthStatus.authenticated) return;
    await _clearSession();
    AppSnackbar.error('Your session has expired. Please log in again.');
  }

  Future<void> _clearSession() async {
    // Stop background GPS sharing before forgetting who is logged in.
    await ref.read(gpsTrackingProvider.notifier).stop();
    await _storage.clear();
    state = const AuthState(AuthStatus.unauthenticated);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
