import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/gps_point.dart';

/// Sends one location to the server (used by the GPS Ping button).
/// The 5-minute background pings use their own small client in
/// tracking_task_handler.dart, because they run in a separate isolate.
abstract interface class GpsRepository {
  Future<void> sendPing(GpsPoint point);
}

/// REAL API: POST /driver/trips/{id}/location
class ApiGpsRepository implements GpsRepository {
  ApiGpsRepository(this._dio);
  final Dio _dio;

  @override
  Future<void> sendPing(GpsPoint point) => guardApi(() async {
    await _dio.post<dynamic>(
      ApiEndpoints.gpsPing(point.tripId),
      data: point.toJson(),
    );
  });
}

class MockGpsRepository implements GpsRepository {
  /// Points "sent" in mock mode (handy when debugging).
  static final List<GpsPoint> sent = [];

  @override
  Future<void> sendPing(GpsPoint point) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    sent.add(point);
  }
}

final gpsRepositoryProvider = Provider<GpsRepository>((ref) {
  if (AppConfig.useMockData) return MockGpsRepository();
  return ApiGpsRepository(ref.read(dioProvider));
});
