import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../models/auth_session.dart';
import '../models/driver.dart';
import 'auth_repository.dart';

/// FAKE login for building the UI before the API is ready.
/// Demo credentials:  driver@adeona.lk (or "driver")  /  driver123
class MockAuthRepository implements AuthRepository {
  static const String demoEmail = 'driver@adeona.lk';
  static const String demoUsername = 'driver';
  static const String demoPassword = 'driver123';

  static const Driver demoDriver = Driver(
    id: '12',
    name: 'Kasun Perera',
    email: demoEmail,
    phone: '+94 77 123 4567',
    employeeNo: 'DRV-0012',
    licenseNo: 'B1234567',
  );

  @override
  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    await Future<void>.delayed(AppConfig.mockDelay); // pretend network time
    final id = login.trim().toLowerCase();
    final validUser = id == demoEmail || id == demoUsername;
    if (!validUser || password != demoPassword) {
      throw const ApiException(
        'Incorrect username or password. Please try again.',
        type: ApiErrorType.validation,
        statusCode: 401,
      );
    }
    return AuthSession(
      token: 'mock-token-${DateTime.now().millisecondsSinceEpoch}',
      driver: demoDriver,
    );
  }

  @override
  Future<void> logout() =>
      Future<void>.delayed(const Duration(milliseconds: 400));
}
