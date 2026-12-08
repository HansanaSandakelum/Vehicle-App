import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/trip_stop.dart';
import '../../data/repository/trip_stops_repository.dart';

/// One trip's stops: ref.watch(tripStopsProvider('12')).
class TripStopsNotifier extends AsyncNotifier<List<TripStop>> {
  TripStopsNotifier(this.tripId);
  final String tripId;

  TripStopsRepository get _repo => ref.read(tripStopsRepositoryProvider);

  @override
  Future<List<TripStop>> build() => _repo.fetch(tripId);

  /// Pull-to-refresh. Errors are ignored here (the card keeps old data).
  Future<void> refresh() async {
    try {
      final fresh = await _repo.fetch(tripId);
      if (ref.mounted) state = AsyncData(fresh);
    } catch (_) {}
  }

  /// Saves, then reloads so the new stop gets its server id.
  /// Throws ApiException on failure (the sheet shows it).
  Future<void> add(TripStop stop) async {
    await _repo.add(stop);
    final fresh = await _repo.fetch(tripId);
    if (ref.mounted) state = AsyncData(fresh);
  }

  Future<void> delete(String stopId) async {
    await _repo.delete(tripId, stopId);
    final current = state.value;
    if (current == null || !ref.mounted) return;
    state = AsyncData(current.where((s) => s.id != stopId).toList());
  }
}

/// autoDispose: fresh data every time Trip Details opens.
final tripStopsProvider = AsyncNotifierProvider.autoDispose
    .family<TripStopsNotifier, List<TripStop>, String>(
      TripStopsNotifier.new,
      retry: (_, _) => null,
    );
