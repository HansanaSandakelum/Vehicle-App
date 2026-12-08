import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:geolocator/geolocator.dart';

/// Why we can't get a location right now.
enum LocationProblem {
  serviceOff, // GPS / Location is switched off on the phone
  denied, // the driver tapped "Don't allow" (we can ask again)
  deniedForever, // "Don't allow" + "Don't ask again" → only Settings can fix
}

/// Small wrapper around geolocator. No UI here (it is also used by the
/// background tracking isolate, which has no screens).
class LocationService {
  LocationService._();

  /// Checks WITHOUT asking the driver anything. null = all good.
  static Future<LocationProblem?> check() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationProblem.serviceOff;
    }
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) return LocationProblem.denied;
    if (permission == LocationPermission.deniedForever) {
      return LocationProblem.deniedForever;
    }
    return null;
  }

  /// Like [check], but shows Android's permission popup if needed.
  static Future<LocationProblem?> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationProblem.serviceOff;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission(); // system popup
    }
    if (permission == LocationPermission.denied) return LocationProblem.denied;
    if (permission == LocationPermission.deniedForever) {
      return LocationProblem.deniedForever;
    }
    return null;
  }

  /// Current position (high accuracy). Waits up to 20 s for a GPS fix; if
  /// that times out (e.g. indoors), falls back to the last known position.
  /// Throws [TimeoutException] if there is no position at all.
  ///
  /// [useLocationManager]: read GPS through Android's own LocationManager
  /// instead of Google Play's "fused" provider. The BACKGROUND service must
  /// use this: the fused provider runs a settings check that needs a visible
  /// screen, and without one it wrongly reports "location disabled". It also
  /// works on phones without Google Play services (e.g. some Huawei models).
  static Future<Position> current({bool useLocationManager = false}) async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: _settings(useLocationManager),
      );
    } on LocationServiceDisabledException {
      if (useLocationManager) rethrow;
      // Fused provider's settings check failed → try plain GPS once.
      return Geolocator.getCurrentPosition(locationSettings: _settings(true));
    } on TimeoutException {
      final last = await Geolocator.getLastKnownPosition(
        forceAndroidLocationManager: useLocationManager,
      );
      if (last != null) return last;
      rethrow;
    }
  }

  static LocationSettings _settings(bool useLocationManager) {
    const timeLimit = Duration(seconds: 20);
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: timeLimit,
        forceLocationManager: useLocationManager,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: timeLimit,
    );
  }

  /// Best-effort position WITHOUT asking the driver anything.
  /// Returns null if GPS is off, permission is missing, or no fix arrives.
  static Future<Position?> tryCurrent() async {
    if (await check() != null) return null;
    try {
      return await current();
    } catch (_) {
      return null;
    }
  }

  static Future<bool> openLocationSettings() =>
      Geolocator.openLocationSettings();
  static Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
