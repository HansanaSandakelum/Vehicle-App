import 'package:adeona_driver/core/location/geo_point.dart';
import 'package:adeona_driver/features/trips/data/mock/mock_trips.dart';
import 'package:adeona_driver/features/trips/data/models/trip.dart';
import 'package:adeona_driver/features/trips/data/models/trip_action.dart';
import 'package:adeona_driver/features/trips/data/models/trip_status.dart';
import 'package:adeona_driver/features/trips/data/models/trip_stop.dart';
import 'package:adeona_driver/features/trips/data/repository/trip_stops_repository.dart';
import 'package:adeona_driver/features/trips/data/repository/trips_repository.dart';
import 'package:adeona_driver/features/trips/presentation/widgets/add_stop_sheet.dart';
import 'package:adeona_driver/features/trips/presentation/widgets/complete_trip_sheet.dart';
import 'package:adeona_driver/features/trips/presentation/widgets/start_trip_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Start Trip is offered only for Assigned trips', () {
    expect(
      TripAction.allowedFor(TripStatus.assigned),
      contains(TripAction.start),
    );
    expect(
      TripAction.allowedFor(TripStatus.inProgress),
      isNot(contains(TripAction.start)),
    );
  });

  test('odometer validators', () {
    expect(validateStartOdometer(''), isNotNull);
    expect(validateStartOdometer('125430'), isNull);

    expect(validateStopOdometer(''), isNull); // optional
    expect(validateStopOdometer('125400', minimum: 125430), contains('less'));
    expect(validateStopOdometer('125500', minimum: 125430), isNull);

    expect(
      validateEndOdometer('125450', 125430, lastStopOdometer: 125468),
      contains('last stop'),
    );
    expect(
      validateEndOdometer('125500', 125430, lastStopOdometer: 125468),
      isNull,
    );
  });

  test(
    'mock start: Assigned → In Progress and becomes the live trip',
    () async {
      final repo = MockTripsRepository();
      await repo.startTrip(
        '15',
        startMileage: 88600,
        location: const GeoPoint(6.9344, 79.8428),
      );
      final trips = await repo.fetchMyTrips();
      final t = trips.firstWhere((t) => t.id == '15');
      expect(t.status, TripStatus.inProgress);
      expect(t.startMileage, 88600);
      expect(t.startedAt, isNotNull);
      expect(t.startLocation?.latitude, 6.9344);
      // Trip 12 is also In Progress, but 15 was started most recently.
      expect(trips.liveTrip?.id, '15');
      expect(MockTripStore.trips.liveTrip?.id, '15');
    },
  );

  test('mock stops: list, add, delete', () async {
    final repo = MockTripStopsRepository();
    expect((await repo.fetch('11')).length, 2);

    await repo.add(
      TripStop(
        tripId: '16',
        name: 'Dambulla – tea break',
        arrivedAt: DateTime.now(),
        odometer: 40600,
      ),
    );
    final stops = await repo.fetch('16');
    expect(stops.single.id, isNotNull);
    expect(stops.maxOdometer, 40600);

    await repo.delete('16', stops.single.id!);
    expect(await repo.fetch('16'), isEmpty);
  });

  test('TripStop JSON', () {
    final list = TripStop.listFromResponse({
      'data': {
        'stops': [
          {
            'id': 2,
            'location_name': 'B',
            'lat': '7.1',
            'lng': 80.2,
            'arrived_at': '2026-11-23T05:00:00Z',
          },
          {
            'id': 1,
            'name': 'A',
            'arrived_at': '2026-11-23T04:00:00Z',
            'odometer': '10',
          },
        ],
      },
    }, tripId: '9');
    expect(list.first.name, 'A'); // sorted by time
    expect(list.last.location?.latitude, 7.1);
    expect(list.first.odometer, 10);

    final body = TripStop(
      tripId: '9',
      name: 'X',
      arrivedAt: DateTime.utc(2026, 11, 23, 4),
    ).toJson();
    expect(body.containsKey('latitude'), isFalse); // no GPS → not sent
    expect(body['arrived_at'], '2026-11-23T04:00:00.000Z');
  });

  test('Trip.fromJson reads start/end times and locations', () {
    final t = Trip.fromJson({
      'id': 1,
      'status': 'completed',
      'started_at': '2026-11-23T01:00:00Z',
      'completed_at': '2026-11-23T05:00:00Z',
      'start_latitude': 6.9,
      'start_longitude': 79.8,
    });
    expect(t.startedAt, isNotNull);
    expect(t.completedAt, isNotNull);
    expect(t.startLocation?.short, '6.90000, 79.80000');
    expect(t.endLocation, isNull);
  });
}
