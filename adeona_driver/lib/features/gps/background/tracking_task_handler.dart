import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/config/app_config.dart';
import '../../../core/location/location_service.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/token_refresher.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/utils/formatters.dart';
import '../data/models/gps_point.dart';

/// Keys for data shared between the app and the background service.
class TrackingKeys {
  TrackingKeys._();
  static const tripId = 'tracking_trip_id';
  static const tripNumber = 'tracking_trip_number';
  static const lastPingAt = 'tracking_last_ping_at';
}

/// Entry point of the background service. It must be a TOP-LEVEL function
/// marked with vm:entry-point so Flutter keeps it in release builds.
@pragma('vm:entry-point')
void startTrackingCallback() {
  FlutterForegroundTask.setTaskHandler(TrackingTaskHandler());
}

/// Runs in a SEPARATE ISOLATE (its own memory, no Riverpod, no screens),
/// inside an Android foreground service. It keeps running when the app is
/// in the background or swiped away.
///
/// Every interval: get GPS → send to server → update the notification →
/// tell the app (if open) via sendDataToMain.
class TrackingTaskHandler extends TaskHandler {
  String? _tripId;
  String _tripNumber = '';
  bool _busy = false;
  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {'Accept': 'application/json'},
    ),
  );

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _tripId = await FlutterForegroundTask.getData<String>(
      key: TrackingKeys.tripId,
    );
    _tripNumber =
        await FlutterForegroundTask.getData<String>(
          key: TrackingKeys.tripNumber,
        ) ??
        '';
    await _ping(); // share once immediately, then every interval
  }

  @override
  void onRepeatEvent(DateTime timestamp) => _ping();

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  /// Tapping the notification opens the app.
  @override
  void onNotificationPressed() => FlutterForegroundTask.launchApp();

  Future<void> _ping() async {
    final tripId = _tripId;
    if (_busy || tripId == null) return; // never run two pings at once
    _busy = true;
    try {
      final position = await LocationService.current(useLocationManager: true);
      final point = GpsPoint.fromPosition(tripId, position, source: 'auto');

      if (!AppConfig.useMockData) {
        // Token comes from encrypted storage (plugins work in this isolate).
        final storage = SessionStorage();
        Future<void> send(String? token) => _dio.post<dynamic>(
          ApiEndpoints.gpsPing(tripId),
          data: point.toJson(),
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
        try {
          await send(await storage.readToken());
        } on DioException catch (e) {
          if (e.response?.statusCode != 401) rethrow;
          // Access token expired: refresh it and try once more. If that
          // fails too, the 401 below stops tracking.
          final fresh = await TokenRefresher(storage).refresh();
          if (fresh == null) rethrow;
          await send(fresh);
        }
      }

      final now = DateTime.now();
      await FlutterForegroundTask.saveData(
        key: TrackingKeys.lastPingAt,
        value: now.toIso8601String(),
      );
      _notify(
        'Sharing every ${_intervalText()} · Last shared ${AppFormat.time(now)}',
      );
      FlutterForegroundTask.sendDataToMain({
        'type': 'ping',
        'at': now.toIso8601String(),
        'lat': position.latitude,
        'lng': position.longitude,
      });
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Token expired: stop tracking; the app will ask the driver to log in.
        FlutterForegroundTask.sendDataToMain({
          'type': 'stopped',
          'reason': 'session',
        });
        await FlutterForegroundTask.stopService();
        return;
      }
      _reportError(ApiException.fromDio(e).message);
    } catch (e, st) {
      // Shows in `flutter run` / logcat while debugging (never in release).
      if (kDebugMode) debugPrint('Tracking ping failed: $e\n$st');
      _reportError('Could not get a GPS location. Will try again.');
    } finally {
      _busy = false;
    }
  }

  void _reportError(String message) {
    _notify('Last attempt failed. Retrying in ${_intervalText()}.');
    FlutterForegroundTask.sendDataToMain({'type': 'error', 'message': message});
  }

  void _notify(String text) {
    FlutterForegroundTask.updateService(
      notificationTitle: 'Trip $_tripNumber – location sharing active',
      notificationText: text,
    );
  }

  String _intervalText() => AppConfig.gpsIntervalText;
}
