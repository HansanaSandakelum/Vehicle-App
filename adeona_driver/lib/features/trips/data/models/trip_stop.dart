import '../../../../core/location/geo_point.dart';
import '../../../../core/utils/json_parsers.dart';

/// A place the driver stopped at during a trip (added from the app).
///
/// Keys match the VMS server: /driver/trips/{id}/stops.
class TripStop {
  const TripStop({
    required this.tripId,
    required this.name,
    required this.arrivedAt,
    this.id,
    this.location,
    this.odometer,
    this.note,
  });

  final String? id; // null until saved
  final String tripId;
  final String name; // e.g. "Kadawatha – guest pickup"
  final DateTime arrivedAt;
  final GeoPoint? location; // GPS captured automatically (may be missing)
  final double? odometer; // optional meter reading (km)
  final String? note;

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'name': name,
      'latitude': location?.latitude,
      'longitude': location?.longitude,
      'accuracy_meters': location?.accuracyMeters,
      'arrived_at': arrivedAt.toUtc().toIso8601String(),
      // The server only accepts a whole-number odometer.
      'odometer': odometer?.round(),
      'note': note,
    };
    body.removeWhere((_, v) => v == null || v == '');
    return body;
  }

  factory TripStop.fromJson(Map<String, dynamic> j, {required String tripId}) {
    return TripStop(
      id: Json.str(j['id']),
      tripId: Json.str(j['trip_id']) ?? tripId,
      name:
          Json.str(j['name']) ??
          Json.str(j['location_name']) ??
          Json.str(j['place']) ??
          'Stop',
      arrivedAt:
          Json.date(j['arrived_at'] ?? j['recorded_at'] ?? j['created_at']) ??
          DateTime.now(),
      location: _location(j),
      odometer: Json.dbl(j['odometer']) ?? Json.dbl(j['meter']),
      note: Json.str(j['note']) ?? Json.str(j['remarks']),
    );
  }

  /// Latitude/longitude (+ accuracy_meters) or null when the stop has no GPS.
  static GeoPoint? _location(Map<String, dynamic> j) {
    final point = GeoPoint.tryParse(
      j['latitude'] ?? j['lat'],
      j['longitude'] ?? j['lng'],
    );
    if (point == null) return null;
    return GeoPoint(
      point.latitude,
      point.longitude,
      accuracyMeters: Json.dbl(j['accuracy_meters']),
    );
  }

  /// Plain list, {"data": [...]} or {"stops": [...]}; oldest first.
  static List<TripStop> listFromResponse(
    dynamic body, {
    required String tripId,
  }) {
    var data = Json.unwrap(body);
    if (data is Map) data = data['stops'] ?? data['items'];
    final stops = Json.list(data)
        .map((j) => TripStop.fromJson(j, tripId: tripId))
        .toList();
    stops.sort((a, b) => a.arrivedAt.compareTo(b.arrivedAt));
    return stops;
  }
}

/// Highest odometer reading among the stops (null if none recorded).
extension TripStopListX on List<TripStop> {
  double? get maxOdometer {
    final readings = map((s) => s.odometer).whereType<double>();
    return readings.isEmpty ? null : readings.reduce((a, b) => a > b ? a : b);
  }
}
