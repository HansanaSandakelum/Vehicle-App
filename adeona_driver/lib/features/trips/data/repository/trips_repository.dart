import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/location/geo_point.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../mock/mock_trips.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';

/// Contract for trips. Screens never know if data is mock or real.
abstract interface class TripsRepository {
  /// All of the driver's trips (active + history).
  Future<List<Trip>> fetchMyTrips();

  /// Assigned → In Progress, with the start odometer and GPS position.
  Future<void> startTrip(
    String tripId, {
    required double startMileage,
    GeoPoint? location,
  });

  /// In Progress → Completed, with the final odometer and GPS position.
  Future<void> completeTrip(
    String tripId, {
    required double endMileage,
    GeoPoint? location,
  });
}

/// REAL API.
class ApiTripsRepository implements TripsRepository {
  ApiTripsRepository(this._dio);
  final Dio _dio;

  /// GET /api/v1/driver/trips
  @override
  Future<List<Trip>> fetchMyTrips() => guardApi(() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.driverTrips);
    return Trip.listFromResponse(response.data);
  });

  /// POST /driver/trips/{id}/start
  /// The server wants a WHOLE-number odometer and a nested location.
  @override
  Future<void> startTrip(
    String tripId, {
    required double startMileage,
    GeoPoint? location,
  }) => guardApi(() async {
    await _dio.post<dynamic>(
      ApiEndpoints.startTrip(tripId),
      data: {
        'start_odometer': startMileage.round(),
        'location': ?_locationJson(location),
      },
    );
  });

  /// POST /driver/trips/{id}/end
  @override
  Future<void> completeTrip(
    String tripId, {
    required double endMileage,
    GeoPoint? location,
  }) => guardApi(() async {
    await _dio.post<dynamic>(
      ApiEndpoints.completeTrip(tripId),
      data: {
        'end_odometer': endMileage.round(),
        'location': ?_locationJson(location),
      },
    );
  });

  /// {"latitude": .., "longitude": .., "accuracy_meters": ..},
  /// or null (left out) without GPS.
  static Map<String, double>? _locationJson(GeoPoint? location) =>
      location == null
      ? null
      : {
          'latitude': location.latitude,
          'longitude': location.longitude,
          'accuracy_meters': ?location.accuracyMeters,
        };
}

/// SAMPLE data with a fake network delay.
class MockTripsRepository implements TripsRepository {
  @override
  Future<List<Trip>> fetchMyTrips() async {
    await Future<void>.delayed(AppConfig.mockDelay);
    return List.unmodifiable(MockTripStore.trips);
  }

  @override
  Future<void> startTrip(
    String tripId, {
    required double startMileage,
    GeoPoint? location,
  }) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    _update(
      tripId,
      (t) => t.copyWith(
        status: TripStatus.inProgress,
        startMileage: startMileage,
        startedAt: DateTime.now(),
        startLocation: location,
      ),
    );
  }

  @override
  Future<void> completeTrip(
    String tripId, {
    required double endMileage,
    GeoPoint? location,
  }) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    _update(
      tripId,
      (t) => t.copyWith(
        status: TripStatus.completed,
        endMileage: endMileage,
        completedAt: DateTime.now(),
        endLocation: location,
      ),
    );
  }

  void _update(String tripId, Trip Function(Trip) change) {
    final i = MockTripStore.trips.indexWhere((t) => t.id == tripId);
    if (i < 0) {
      throw const ApiException('Trip not found.', type: ApiErrorType.notFound);
    }
    MockTripStore.trips[i] = change(MockTripStore.trips[i]);
  }
}

/// THE SWITCH between mock and real data.
final tripsRepositoryProvider = Provider<TripsRepository>((ref) {
  if (AppConfig.useMockData) return MockTripsRepository();
  return ApiTripsRepository(ref.read(dioProvider));
});
