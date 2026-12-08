import '../../../../core/location/geo_point.dart';
import '../models/trip_stop.dart';

/// SAMPLE stops for the mock trips (changeable, so add/delete work).
class MockTripStopsStore {
  MockTripStopsStore._();

  static final Map<String, List<TripStop>> stops = _seed();

  static Map<String, List<TripStop>> _seed() {
    final now = DateTime.now();
    DateTime at(int dayOffset, int h, int m) =>
        DateTime(now.year, now.month, now.day + dayOffset, h, m);

    return {
      '12': [
        TripStop(
          id: 's1',
          tripId: '12',
          name: 'Kadawatha – guest pickup',
          arrivedAt: at(0, 7, 20),
          location: const GeoPoint(7.0012, 79.9506, accuracyMeters: 9),
          odometer: 125468,
          note: 'Picked up 6 guests',
        ),
      ],
      '11': [
        TripStop(
          id: 's2',
          tripId: '11',
          name: 'Kandy – lunch break',
          arrivedAt: at(-1, 8, 10),
          location: const GeoPoint(7.2906, 80.6337),
          odometer: 125228,
        ),
        TripStop(
          id: 's3',
          tripId: '11',
          name: 'Ramboda Falls – photo stop',
          arrivedAt: at(-1, 10, 5),
          location: const GeoPoint(7.0567, 80.6971),
          odometer: 125372,
        ),
      ],
    };
  }
}
