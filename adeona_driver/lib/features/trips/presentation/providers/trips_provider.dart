import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/geo_point.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../gps/presentation/providers/gps_tracking_provider.dart';
import '../../data/models/trip.dart';
import '../../data/models/trip_status.dart';
import '../../data/repository/trips_repository.dart';

/// Holds the driver's trips as an AsyncValue: loading / data / error.
///
/// "AsyncNotifier" = a Notifier whose first value comes from a Future.
/// Screens use `ref.watch(tripsProvider).when(loading:, error:, data:)`.
class TripsNotifier extends AsyncNotifier<List<Trip>> {
  @override
  Future<List<Trip>> build() {
    // Re-load automatically if a different driver logs in.
    final loggedIn = ref.watch(
      authProvider.select((s) => s.status == AuthStatus.authenticated),
    );
    ref.watch(authProvider.select((s) => s.driver?.id));
    // Logged out → no trips (and no live trip, so GPS stays off).
    if (!loggedIn) return Future.value(const <Trip>[]);
    return ref.read(tripsRepositoryProvider).fetchMyTrips();
  }

  /// Pull-to-refresh / refresh button.
  /// Keeps the old list on screen while loading. If refreshing fails but we
  /// already have a list, keep showing it and just show a snackbar.
  Future<void> refresh() async {
    try {
      final trips = await ref.read(tripsRepositoryProvider).fetchMyTrips();
      if (ref.mounted) state = AsyncData(trips);
    } catch (e, st) {
      if (!ref.mounted) return;
      if (state.hasValue) {
        AppSnackbar.error(
          e is ApiException ? e.message : 'Could not refresh trips.',
        );
      } else {
        state = AsyncError(e, st);
      }
    }
  }

  /// Start Trip: save on the server → reload the lists. The Home screen's
  /// GpsAutoSync then sees the new live trip and turns on 5-minute sharing.
  /// Throws ApiException if the server refuses (the sheet shows it).
  Future<void> startTrip(
    Trip trip, {
    required double startMileage,
    GeoPoint? location,
  }) async {
    await ref
        .read(tripsRepositoryProvider)
        .startTrip(trip.id, startMileage: startMileage, location: location);
    await _reloadOr(
      trip.copyWith(
        status: TripStatus.inProgress,
        startMileage: startMileage,
        startedAt: DateTime.now(),
        startLocation: location,
      ),
    );
  }

  /// Complete Trip: save on the server → stop GPS → reload the lists.
  /// Throws ApiException if the server refuses (the sheet shows it).
  Future<void> completeTrip(
    Trip trip, {
    required double endMileage,
    GeoPoint? location,
  }) async {
    await ref
        .read(tripsRepositoryProvider)
        .completeTrip(trip.id, endMileage: endMileage, location: location);

    // The trip is over: stop 5-minute location sharing straight away.
    await ref.read(gpsTrackingProvider.notifier).stop();
    await _reloadOr(
      trip.copyWith(
        status: TripStatus.completed,
        endMileage: endMileage,
        completedAt: DateTime.now(),
        endLocation: location,
      ),
    );
  }

  /// Reload the trips. If that fails (e.g. the signal dropped right after
  /// saving), put [changed] into the list ourselves so the screen is right.
  Future<void> _reloadOr(Trip changed) async {
    if (!ref.mounted) return;
    try {
      final fresh = await ref.read(tripsRepositoryProvider).fetchMyTrips();
      if (ref.mounted) state = AsyncData(fresh);
    } catch (_) {
      if (!ref.mounted) return;
      final current = state.value ?? const <Trip>[];
      state = AsyncData([
        for (final t in current) t.id == changed.id ? changed : t,
      ]);
    }
  }
}

/// One trip by id (or null if not loaded / not found).
/// "family" = a provider that takes a parameter: ref.watch(tripByIdProvider('12'))
final tripByIdProvider = Provider.family<Trip?, String>((ref, tripId) {
  return ref
      .watch(tripsProvider)
      .value
      ?.where((t) => t.id == tripId)
      .firstOrNull;
});

final tripsProvider = AsyncNotifierProvider<TripsNotifier, List<Trip>>(
  TripsNotifier.new,
  // Riverpod 3 retries failed providers automatically by default. We turn
  // that off, so the driver sees the error + Retry button straight away.
  retry: (_, _) => null,
);
