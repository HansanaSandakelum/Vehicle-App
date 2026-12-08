import '../../../../core/location/geo_point.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';
import '../models/vehicle.dart';

/// SAMPLE trips for building the UI before the API is ready.
/// Dates are relative to "today" so the data always looks fresh.
///
/// [MockTripStore.trips] is a normal (changeable) list, so later phases can
/// "complete" a trip in mock mode and see the change on screen.
class MockTripStore {
  MockTripStore._();
  static final List<Trip> trips = _buildMockTrips();
}

const _van = Vehicle(
  id: 'v1',
  number: 'CAB-4521',
  model: 'Toyota KDH High Roof',
  passengerCapacity: 14,
  tankCapacityLitres: 70,
);

const _car = Vehicle(
  id: 'v2',
  number: 'PH-7788',
  model: 'Toyota Prius',
  passengerCapacity: 4,
  tankCapacityLitres: 45,
);

const _bus = Vehicle(
  id: 'v3',
  number: 'NB-2210',
  model: 'Toyota Coaster',
  passengerCapacity: 29,
  tankCapacityLitres: 95,
);

List<Trip> _buildMockTrips() {
  final now = DateTime.now();
  DateTime day(int offset, int hour, int minute) =>
      DateTime(now.year, now.month, now.day + offset, hour, minute);

  Trip trip(
    String id,
    TripStatus status,
    String client,
    String? phone,
    String from,
    String to,
    DateTime departure,
    Vehicle vehicle, {
    double? start,
    double? end,
    DateTime? started,
    DateTime? completed,
    GeoPoint? startAt,
    List<String> via = const [],
  }) {
    return Trip(
      waypoints: via,
      startedAt: started,
      completedAt: completed,
      startLocation: startAt,
      id: id,
      tripNumber: 'TRIP-${id.padLeft(6, '0')}',
      status: status,
      clientName: client,
      clientPhone: phone,
      pickupLocation: from,
      destination: to,
      departureAt: departure,
      vehicle: vehicle,
      startMileage: start,
      endMileage: end,
    );
  }

  return [
    // ---- In Progress (shows the live banner) ----
    trip(
      '12',
      TripStatus.inProgress,
      'Ceylon Tea Tours (Pvt) Ltd',
      '0771234567',
      'Bandaranaike Intl. Airport, Katunayake',
      'Kandy City Centre',
      day(0, 6, 30),
      _van,
      via: const ['Pinnawala Elephant Orphanage', 'Kadugannawa Pass'],
      start: 125430,
      started: day(0, 6, 35),
      startAt: const GeoPoint(7.1808, 79.8841), // BIA
    ),

    // ---- Assigned (upcoming) ----
    trip(
      '15',
      TripStatus.assigned,
      'Nimal Fernando',
      '0712345678',
      'Colombo Fort Railway Station',
      'Galle Fort',
      day(1, 7, 0),
      _car,
    ),
    trip(
      '16',
      TripStatus.assigned,
      'Jetwing Hotels',
      '0112345678',
      'Negombo Beach Park',
      'Sigiriya Rock Fortress',
      day(3, 5, 30),
      _bus,
      via: const [
        'Kurunegala Clock Tower',
        'Dambulla Cave Temple',
        'Habarana Village',
      ],
    ),

    // ---- Completed (history) ----
    trip(
      '11',
      TripStatus.completed,
      'Sunrise Travels',
      '0759876543',
      'Colombo 03, Kollupitiya',
      'Nuwara Eliya Town',
      day(-1, 5, 0),
      _van,
      start: 125112,
      end: 125430,
      started: day(-1, 5, 10),
      completed: day(-1, 11, 40),
      startAt: const GeoPoint(6.9110, 79.8510), // Kollupitiya
    ),
    trip(
      '9',
      TripStatus.completed,
      'Dilani Wickramasinghe',
      '0778889990',
      'Mount Lavinia Hotel',
      'Ella Railway Station',
      day(-4, 4, 45),
      _car,
      start: 88210,
      end: 88485,
    ),
    trip(
      '7',
      TripStatus.completed,
      'Blue Ocean Resorts',
      null,
      'Kandy Temple of the Tooth',
      'Trincomalee Nilaveli Beach',
      day(-8, 6, 15),
      _bus,
      start: 40250,
      end: 40468,
    ),
    trip(
      '4',
      TripStatus.completed,
      'Asanka Silva',
      '0701112233',
      'Colombo Airport Road',
      'Bentota Beach Hotel',
      day(-15, 9, 0),
      _car,
      start: 87990,
      end: 88102,
    ),
  ];
}
