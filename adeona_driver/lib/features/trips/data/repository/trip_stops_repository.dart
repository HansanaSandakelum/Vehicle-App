import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../mock/mock_trip_stops.dart';
import '../models/trip_stop.dart';

/// Contract for the stops a driver records during a trip.
abstract interface class TripStopsRepository {
  Future<List<TripStop>> fetch(String tripId);
  Future<void> add(TripStop stop);
  Future<void> delete(String tripId, String stopId);
}

/// REAL API: /driver/trips/{id}/stops
/// The server accepts and deletes stops only while the trip is IN_PROGRESS,
/// and only for a driver assigned to the trip.
class ApiTripStopsRepository implements TripStopsRepository {
  ApiTripStopsRepository(this._dio);
  final Dio _dio;

  /// GET /driver/trips/{id}/stops
  @override
  Future<List<TripStop>> fetch(String tripId) => guardApi(() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.tripStops(tripId));
    return TripStop.listFromResponse(response.data, tripId: tripId);
  });

  /// POST /driver/trips/{id}/stops
  @override
  Future<void> add(TripStop stop) => guardApi(() async {
    await _dio.post<dynamic>(
      ApiEndpoints.tripStops(stop.tripId),
      data: stop.toJson(),
    );
  });

  /// DELETE /driver/trips/{id}/stops/{stopId}
  @override
  Future<void> delete(String tripId, String stopId) => guardApi(() async {
    await _dio.delete<dynamic>(ApiEndpoints.tripStop(tripId, stopId));
  });
}

/// SAMPLE data kept in memory.
class MockTripStopsRepository implements TripStopsRepository {
  @override
  Future<List<TripStop>> fetch(String tripId) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    final stops = [...?MockTripStopsStore.stops[tripId]];
    stops.sort((a, b) => a.arrivedAt.compareTo(b.arrivedAt));
    return stops;
  }

  @override
  Future<void> add(TripStop stop) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    MockTripStopsStore.stops
        .putIfAbsent(stop.tripId, () => [])
        .add(
          TripStop(
            id: 's${DateTime.now().millisecondsSinceEpoch}',
            tripId: stop.tripId,
            name: stop.name,
            arrivedAt: stop.arrivedAt,
            location: stop.location,
            odometer: stop.odometer,
            note: stop.note,
          ),
        );
  }

  @override
  Future<void> delete(String tripId, String stopId) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    MockTripStopsStore.stops[tripId]?.removeWhere((s) => s.id == stopId);
  }
}

/// THE SWITCH between mock and real data.
final tripStopsRepositoryProvider = Provider<TripStopsRepository>((ref) {
  if (AppConfig.useMockData) return MockTripStopsRepository();
  return ApiTripStopsRepository(ref.read(dioProvider));
});
