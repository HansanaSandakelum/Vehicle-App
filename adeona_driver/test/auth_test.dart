import 'package:adeona_driver/core/network/api_exception.dart';
import 'package:adeona_driver/core/utils/validators.dart';
import 'package:adeona_driver/features/auth/data/models/auth_session.dart';
import 'package:adeona_driver/features/auth/data/models/driver.dart';
import 'package:adeona_driver/features/auth/data/repository/mock_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = MockAuthRepository();

  test('mock login succeeds with demo credentials', () async {
    final session = await repo.login(
      login: 'DRIVER@adeona.lk ',
      password: 'driver123',
    );
    expect(session.token, startsWith('mock-token-'));
    expect(session.driver.firstName, 'Kasun');
    expect(session.driver.initials, 'KP');
  });

  test('mock login fails with wrong password', () {
    expect(
      repo.login(login: 'driver', password: 'wrong'),
      throwsA(isA<ApiException>()),
    );
  });

  test('AuthSession parses common response shapes', () {
    final a = AuthSession.fromJson({
      'token': 't1',
      'user': {'id': 1, 'name': 'A B'},
    });
    final b = AuthSession.fromJson({
      'data': {
        'access_token': 't2',
        'driver': {'name': 'C'},
      },
    });
    expect(a.token, 't1');
    expect(a.driver.id, '1');
    expect(b.token, 't2');
    expect(b.driver.name, 'C');
  });

  test('Driver json round-trip', () {
    final d = Driver.fromJson(MockAuthRepository.demoDriver.toJson());
    expect(d.employeeNo, 'DRV-0012');
  });

  test('validators', () {
    expect(
      Validators.required('  ', 'your password'),
      'Please enter your password',
    );
    expect(Validators.required('x', 'x'), isNull);
    expect(
      Validators.positiveNumber('0', 'fuel quantity'),
      contains('more than 0'),
    );
    expect(
      Validators.positiveNumber('60', 'fuel quantity', max: 50),
      contains('cannot'),
    );
  });
}
