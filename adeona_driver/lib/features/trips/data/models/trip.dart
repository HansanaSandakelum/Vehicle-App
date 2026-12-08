import 'dart:convert';

import '../../../../core/location/geo_point.dart';
import '../../../../core/utils/json_parsers.dart';
import 'trip_status.dart';
import 'vehicle.dart';

/// One trip assigned to the driver.
///
/// ⚠️ TODO(api): JSON keys below are GUESSES (several spellings accepted).
/// When you get the real response, adjust [Trip.fromJson] only.
class Trip {
  const Trip({
    required this.id,
    required this.tripNumber,
    required this.status,
    required this.clientName,
    required this.pickupLocation,
    required this.destination,
    required this.vehicle,
    this.waypoints = const [],
    this.clientPhone,
    this.departureAt,
    this.startMileage,
    this.endMileage,
    this.startedAt,
    this.completedAt,
    this.startLocation,
    this.endLocation,
  });

  final String id; // used in API URLs: /trips/{id}/...
  final String tripNumber; // shown to the driver: TRIP-000012
  final TripStatus status;
  final String clientName;
  final String? clientPhone;
  final String pickupLocation;
  final String destination;

  /// Planned stops between pickup and destination, in order
  /// (the office adds them as "Intermediate Waypoints & Stops").
  final List<String> waypoints;
  final DateTime? departureAt;
  final Vehicle vehicle;
  final double? startMileage; // odometer at start (km)
  final double? endMileage; // odometer at end (km)
  final DateTime? startedAt; // when the driver tapped Start Trip
  final DateTime? completedAt; // when the driver ended the trip
  final GeoPoint? startLocation; // GPS where the trip was started
  final GeoPoint? endLocation; // GPS where the trip was ended

  /// km travelled = end − start (only when both are known).
  double? get kmTravelled {
    if (startMileage == null || endMileage == null) return null;
    final km = endMileage! - startMileage!;
    return km < 0 ? null : km;
  }

  factory Trip.fromJson(Map<String, dynamic> j) {
    final client = j['client'] is Map
        ? Map<String, dynamic>.from(j['client'] as Map)
        : const <String, dynamic>{};
    // The VMS server nests the vehicle in the (latest) assignment:
    // {"trip_assignments": [{"vehicle": {...}, "driver": {...}}]}
    final assignments = Json.list(j['trip_assignments'] ?? j['assignments']);
    final assigned = assignments.isEmpty ? null : assignments.last['vehicle'];
    final vehicleJson = j['vehicle'] is Map
        ? Map<String, dynamic>.from(j['vehicle'] as Map)
        : assigned is Map
        ? Map<String, dynamic>.from(assigned)
        : j; // flat keys fallback
    final id = Json.str(j['id']) ?? '';

    return Trip(
      id: id,
      tripNumber:
          Json.str(j['trip_number']) ??
          Json.str(j['tripNumber']) ??
          Json.str(j['trip_no']) ??
          'TRIP-$id',
      status: TripStatus.fromApi(j['status']),
      clientName:
          Json.str(client['name']) ??
          Json.str(j['client_name']) ??
          Json.str(j['customer_name']) ??
          'Client',
      clientPhone:
          Json.str(client['phone']) ??
          Json.str(j['customer_contact']) ??
          Json.str(j['client_phone']) ??
          Json.str(j['customer_phone']),
      pickupLocation:
          Json.str(j['pickup_location']) ?? Json.str(j['pickup']) ?? '-',
      destination:
          Json.str(j['destination']) ?? Json.str(j['drop_location']) ?? '-',
      waypoints: _parseWaypoints(
        j['intermediate_locations'] ??
            j['intermediateLocations'] ??
            j['waypoints'],
      ),
      departureAt: _parseDeparture(j),
      vehicle: Vehicle.fromJson(vehicleJson),
      startMileage:
          Json.dbl(j['start_odometer']) ??
          Json.dbl(j['start_mileage']) ??
          Json.dbl(j['start_meter']),
      endMileage:
          Json.dbl(j['end_odometer']) ??
          Json.dbl(j['end_mileage']) ??
          Json.dbl(j['end_meter']),
      startedAt: Json.date(j['started_at'] ?? j['start_time']),
      completedAt: Json.date(
        j['completed_at'] ?? j['ended_at'] ?? j['end_time'],
      ),
      startLocation: GeoPoint.tryParse(
        j['start_latitude'],
        j['start_longitude'],
      ),
      endLocation: GeoPoint.tryParse(j['end_latitude'], j['end_longitude']),
    );
  }

  /// The web portal saves waypoints as a list of place names:
  ///   ["Pinnawala Elephant Orphanage", "Sigiriya Rock"]
  /// The server may send that list as real JSON or as a JSON-encoded string
  /// ('["A","B"]'), and items may be objects ({"name"/"location": ".."}).
  /// Any other text is treated as ONE waypoint (names contain commas,
  /// e.g. "Cinnamon Grand, Colombo", so we never split on commas).
  static List<String> _parseWaypoints(dynamic raw) {
    if (raw is String) {
      final s = raw.trim();
      if (s.isEmpty || s == 'null') return const [];
      if (s.startsWith('[')) {
        try {
          return _parseWaypoints(jsonDecode(s));
        } on FormatException {
          return [s];
        }
      }
      return [s];
    }
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          ?Json.str(
            item['name'] ??
                item['location'] ??
                item['place'] ??
                item['address'],
          )?.trim()
        else
          ?Json.str(item)?.trim(),
    ].where((w) => w.isNotEmpty).toList();
  }

  /// Accepts "start_datetime" (VMS server), "departure_at" (full date-time)
  /// OR "departure_date" + "departure_time".
  static DateTime? _parseDeparture(Map<String, dynamic> j) {
    final full = Json.date(
      j['start_datetime'] ?? j['departure_at'] ?? j['departure_datetime'],
    );
    if (full != null) return full;
    final date = Json.date(j['departure_date']);
    if (date == null) return null;
    final time = Json.str(j['departure_time']); // "08:30" or "08:30:00"
    if (time == null) return date;
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  /// Handles a plain list, {"data": [...]}, {"trips": [...]},
  /// or {"active": [...], "history": [...]}.
  static List<Trip> listFromResponse(dynamic body) {
    final data = Json.unwrap(body);
    if (data is List) return Json.list(data).map(Trip.fromJson).toList();
    if (data is Map) {
      final all = <Map<String, dynamic>>[];
      for (final key in ['trips', 'items', 'active', 'history', 'completed']) {
        all.addAll(Json.list(data[key]));
      }
      return all.map(Trip.fromJson).toList();
    }
    return const [];
  }

  /// Makes a changed copy (used when a trip is started or completed).
  Trip copyWith({
    TripStatus? status,
    double? startMileage,
    double? endMileage,
    DateTime? startedAt,
    DateTime? completedAt,
    GeoPoint? startLocation,
    GeoPoint? endLocation,
  }) {
    return Trip(
      id: id,
      tripNumber: tripNumber,
      status: status ?? this.status,
      clientName: clientName,
      clientPhone: clientPhone,
      pickupLocation: pickupLocation,
      destination: destination,
      waypoints: waypoints,
      departureAt: departureAt,
      vehicle: vehicle,
      startMileage: startMileage ?? this.startMileage,
      endMileage: endMileage ?? this.endMileage,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      startLocation: startLocation ?? this.startLocation,
      endLocation: endLocation ?? this.endLocation,
    );
  }
}

/// Helpers to split the list into the two tabs.
extension TripListX on List<Trip> {
  /// In Progress first, then Assigned by soonest departure.
  List<Trip> get active {
    final list = where((t) => !t.status.isHistory).toList();
    list.sort((a, b) {
      final aLive = a.status == TripStatus.inProgress ? 0 : 1;
      final bLive = b.status == TripStatus.inProgress ? 0 : 1;
      if (aLive != bLive) return aLive - bLive;
      return _compareDates(a.departureAt, b.departureAt);
    });
    return list;
  }

  /// Newest first.
  List<Trip> get history {
    final list = where((t) => t.status.isHistory).toList();
    list.sort((a, b) => _compareDates(b.departureAt, a.departureAt));
    return list;
  }

  /// The trip currently In Progress (for the live banner and GPS tracking).
  /// If several are In Progress, the most recently STARTED one wins.
  Trip? get liveTrip {
    final live = where((t) => t.status == TripStatus.inProgress).toList();
    live.sort((a, b) => _compareDates(b.startedAt, a.startedAt));
    return live.firstOrNull;
  }
}

int _compareDates(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return a.compareTo(b);
}
