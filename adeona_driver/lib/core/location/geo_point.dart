import 'package:geolocator/geolocator.dart';

import '../utils/json_parsers.dart';

/// A simple latitude/longitude pair (+ accuracy), used in our models so
/// they don't depend on the GPS plugin's own Position class.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude, {this.accuracyMeters});

  final double latitude;
  final double longitude;
  final double? accuracyMeters;

  factory GeoPoint.fromPosition(Position p) =>
      GeoPoint(p.latitude, p.longitude, accuracyMeters: p.accuracy);

  /// Returns null unless BOTH values are valid numbers.
  static GeoPoint? tryParse(dynamic lat, dynamic lng) {
    final a = Json.dbl(lat);
    final b = Json.dbl(lng);
    return (a == null || b == null) ? null : GeoPoint(a, b);
  }

  /// "6.92710, 79.86120"
  String get short =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}
