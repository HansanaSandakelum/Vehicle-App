import 'package:adeona_driver/features/trips/data/mock/mock_trips.dart';
import 'package:adeona_driver/features/trips/data/models/trip.dart';
import 'package:adeona_driver/features/trips/data/models/trip_action.dart';
import 'package:adeona_driver/features/trips/data/models/trip_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('status parsing accepts many spellings', () {
    expect(TripStatus.fromApi('IN_PROGRESS'), TripStatus.inProgress);
    expect(TripStatus.fromApi('In Progress'), TripStatus.inProgress);
    expect(TripStatus.fromApi('assigned'), TripStatus.assigned);
    expect(TripStatus.fromApi('COMPLETED'), TripStatus.completed);
    expect(TripStatus.fromApi(null), TripStatus.unknown);
  });

  test('Trip.fromJson with nested and flat keys', () {
    final t = Trip.fromJson({
      'id': 12,
      'trip_number': 'TRIP-000012',
      'status': 'IN_PROGRESS',
      'client': {'name': 'ABC', 'phone': '0771234567'},
      'pickup_location': 'Colombo',
      'destination': 'Kandy',
      'departure_date': '2026-11-18',
      'departure_time': '08:30:00',
      'vehicle': {'vehicle_number': 'CAB-1', 'passenger_capacity': '14'},
      'start_mileage': '1000',
      'end_mileage': 1120.5,
    });
    expect(t.id, '12');
    expect(t.clientPhone, '0771234567');
    expect(t.departureAt, DateTime(2026, 11, 18, 8, 30));
    expect(t.vehicle.passengerCapacity, 14);
    expect(t.kmTravelled, 120.5);

    final flat = Trip.fromJson({
      'id': '3',
      'client_name': 'X',
      'vehicle_number': 'PH-1',
    });
    expect(flat.tripNumber, 'TRIP-3');
    expect(flat.vehicle.number, 'PH-1');
  });

  test('list response shapes', () {
    expect(
      Trip.listFromResponse([
        {'id': 1},
      ]).length,
      1,
    );
    expect(
      Trip.listFromResponse({
        'data': [
          {'id': 1},
          {'id': 2},
        ],
      }).length,
      2,
    );
    expect(
      Trip.listFromResponse({
        'active': [
          {'id': 1},
        ],
        'history': [
          {'id': 2},
        ],
      }).length,
      2,
    );
  });

  test('mock trips split into tabs, live trip first', () {
    final trips = MockTripStore.trips;
    expect(trips.active.first.status, TripStatus.inProgress);
    expect(trips.active.length, 3);
    expect(trips.history.length, 4);
    expect(trips.liveTrip?.tripNumber, 'TRIP-000012');
  });

  test('allowed actions per status', () {
    expect(
      TripAction.allowedFor(TripStatus.inProgress),
      contains(TripAction.complete),
    );
    expect(
      TripAction.allowedFor(TripStatus.assigned),
      isNot(contains(TripAction.fuel)),
    );
    expect(
      TripAction.allowedFor(TripStatus.completed),
      isNot(contains(TripAction.complete)),
    );
  });
}
