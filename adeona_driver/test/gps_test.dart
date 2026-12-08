import 'package:adeona_driver/core/config/app_config.dart';
import 'package:adeona_driver/features/gps/data/models/gps_point.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  Position pos({double speed = 10, double heading = 90}) => Position(
    latitude: 6.9271,
    longitude: 79.8612,
    timestamp: DateTime.utc(2026, 11, 23, 3, 30),
    accuracy: 8,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: heading,
    headingAccuracy: 0,
    speed: speed,
    speedAccuracy: 0,
  );

  test('GpsPoint converts speed to km/h and builds the API body', () {
    final p = GpsPoint.fromPosition('12', pos(), source: 'auto');
    expect(p.speedKmh, closeTo(36, 0.001)); // 10 m/s = 36 km/h
    final json = p.toJson();
    expect(json['latitude'], 6.9271);
    expect(json['accuracy_meters'], isNotNull);
    expect(json.keys, containsAll(['latitude', 'longitude']));
    expect(json.containsKey('source'), isFalse);
  });

  test('unknown speed/heading (negative) become null', () {
    final p = GpsPoint.fromPosition(
      '12',
      pos(speed: -1, heading: -1),
      source: 'manual',
    );
    expect(p.speedKmh, isNull);
    expect(p.heading, isNull);
  });

  test('default interval is 5 minutes', () {
    expect(AppConfig.gpsInterval, const Duration(minutes: 5));
    expect(AppConfig.gpsIntervalLabel, '5-Min');
  });
}
