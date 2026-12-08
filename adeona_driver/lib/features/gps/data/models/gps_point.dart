import 'package:geolocator/geolocator.dart';

/// One location sent to the server.
class GpsPoint {
  const GpsPoint({
    required this.tripId,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    required this.source,
    this.accuracyMeters,
    this.speedKmh,
    this.heading,
  });

  final String tripId;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;
  final String source; // "manual" (GPS Ping button) or "auto" (5-minute)
  final double? accuracyMeters;
  final double? speedKmh;
  final double? heading;

  factory GpsPoint.fromPosition(
    String tripId,
    Position p, {
    required String source,
  }) {
    return GpsPoint(
      tripId: tripId,
      latitude: p.latitude,
      longitude: p.longitude,
      recordedAt: p.timestamp,
      source: source,
      accuracyMeters: p.accuracy,
      // geolocator gives metres/second; negative means "unknown".
      speedKmh: p.speed >= 0 ? p.speed * 3.6 : null,
      heading: p.heading >= 0 ? p.heading : null,
    );
  }

  /// Body for POST /driver/trips/{id}/location
  /// (source is kept in the app only; the server has no field for it).
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'accuracy_meters': ?accuracyMeters,
    'speed_kmh': ?speedKmh,
    'heading_deg': ?heading,
  };
}
