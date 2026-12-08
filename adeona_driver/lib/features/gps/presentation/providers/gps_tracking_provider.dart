import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../trips/data/models/trip.dart';
import '../../background/tracking_task_handler.dart';

/// What the app knows about background tracking.
class GpsTrackingState {
  const GpsTrackingState({
    this.isActive = false,
    this.tripId,
    this.lastPingAt,
    this.lastError,
  });

  final bool isActive;
  final String? tripId;
  final DateTime? lastPingAt;
  final String? lastError;

  GpsTrackingState copyWith({
    DateTime? lastPingAt,
    String? lastError,
    bool clearError = false,
  }) => GpsTrackingState(
    isActive: isActive,
    tripId: tripId,
    lastPingAt: lastPingAt ?? this.lastPingAt,
    lastError: clearError ? null : (lastError ?? this.lastError),
  );
}

/// Starts/stops the foreground service and listens to its messages.
class GpsTrackingNotifier extends Notifier<GpsTrackingState> {
  bool _busy = false; // prevents start/stop running twice at the same time

  @override
  GpsTrackingState build() {
    _initService();
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
    ref.onDispose(
      () => FlutterForegroundTask.removeTaskDataCallback(_onTaskData),
    );
    _restoreIfRunning();
    return const GpsTrackingState();
  }

  void _initService() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'trip_location_sharing',
        channelName: 'Trip location sharing',
        channelDescription:
            'Shown while your live trip location is being shared.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(
          AppConfig.gpsInterval.inMilliseconds,
        ),
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  /// The service may still be running from before the app was closed.
  Future<void> _restoreIfRunning() async {
    if (!await FlutterForegroundTask.isRunningService) return;
    final tripId = await FlutterForegroundTask.getData<String>(
      key: TrackingKeys.tripId,
    );
    final last = await FlutterForegroundTask.getData<String>(
      key: TrackingKeys.lastPingAt,
    );
    if (!ref.mounted) return;
    state = GpsTrackingState(
      isActive: true,
      tripId: tripId,
      lastPingAt: last == null ? null : DateTime.tryParse(last),
    );
  }

  /// Messages from the background isolate.
  void _onTaskData(Object data) {
    if (data is! Map) return;
    switch (data['type']) {
      case 'ping':
        state = state.copyWith(
          lastPingAt: DateTime.tryParse('${data['at']}'),
          clearError: true,
        );
      case 'error':
        state = state.copyWith(lastError: '${data['message']}');
      case 'stopped':
        state = const GpsTrackingState();
        AppSnackbar.error('Location sharing stopped: please log in again.');
    }
  }

  /// Start sharing for [trip]. Location permission must already be OK.
  /// [askNotificationPermission]: show Android 13's notification popup.
  Future<bool> start(Trip trip, {bool askNotificationPermission = true}) async {
    if (_busy) return false;
    _busy = true;
    try {
      if (state.isActive && state.tripId == trip.id) return true;
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }

      if (askNotificationPermission &&
          await FlutterForegroundTask.checkNotificationPermission() !=
              NotificationPermission.granted) {
        await FlutterForegroundTask.requestNotificationPermission();
      }

      await FlutterForegroundTask.saveData(
        key: TrackingKeys.tripId,
        value: trip.id,
      );
      await FlutterForegroundTask.saveData(
        key: TrackingKeys.tripNumber,
        value: trip.tripNumber,
      );
      await FlutterForegroundTask.removeData(key: TrackingKeys.lastPingAt);

      final result = await FlutterForegroundTask.startService(
        serviceTypes: const [ForegroundServiceTypes.location],
        notificationTitle: 'Trip ${trip.tripNumber} – location sharing active',
        notificationText: 'Getting your first location...',
        callback: startTrackingCallback,
      );
      if (result is ServiceRequestFailure) {
        state = GpsTrackingState(
          lastError: 'Could not start location sharing.',
        );
        return false;
      }
      state = GpsTrackingState(isActive: true, tripId: trip.id);
      return true;
    } finally {
      _busy = false;
    }
  }

  /// Stop sharing (trip completed, logout, no live trip).
  Future<void> stop() async {
    // Wait if a start() is still running, so it can't restart us afterwards.
    while (_busy) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
    await FlutterForegroundTask.removeData(key: TrackingKeys.tripId);
    if (ref.mounted) state = const GpsTrackingState();
  }

  /// Called whenever the trips list changes: keep tracking in sync with the
  /// In Progress trip. Never shows popups; if permission is missing the
  /// banner shows "GPS Off" and the driver can tap it to fix.
  Future<void> syncWithLiveTrip(Trip? live) async {
    if (_busy) return;
    if (live == null) {
      if (state.isActive) await stop();
      return;
    }
    if (state.isActive && state.tripId == live.id) return;
    if (await LocationService.check() != null) {
      return; // needs the driver's help
    }
    await start(live, askNotificationPermission: false);
  }
}

final gpsTrackingProvider =
    NotifierProvider<GpsTrackingNotifier, GpsTrackingState>(
      GpsTrackingNotifier.new,
    );

/// Simple yes/no used by the home banner badge.
final gpsTrackingActiveProvider = Provider<bool>(
  (ref) => ref.watch(gpsTrackingProvider).isActive,
);
