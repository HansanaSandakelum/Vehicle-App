import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/dio_client.dart';
import 'api_auth_repository.dart';
import 'auth_repository.dart';
import 'mock_auth_repository.dart';

/// THE SWITCH: mock data or real API, decided by AppConfig.useMockData.
/// Every feature will have a provider like this one.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useMockData) return MockAuthRepository();
  return ApiAuthRepository(ref.read(dioProvider));
});
