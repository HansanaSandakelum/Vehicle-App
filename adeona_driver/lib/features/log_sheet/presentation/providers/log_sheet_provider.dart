import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/snackbars.dart';
import '../../data/models/journey_entry.dart';
import '../../data/models/log_sheet.dart';
import '../../data/repository/log_sheet_repository.dart';

/// Holds one trip's log sheet and the actions that change it.
///
/// A "family" notifier receives its parameter (the trip id) in the
/// constructor: ref.watch(logSheetProvider('12')).
class LogSheetNotifier extends AsyncNotifier<LogSheet> {
  LogSheetNotifier(this.tripId);
  final String tripId;

  LogSheetRepository get _repo => ref.read(logSheetRepositoryProvider);

  @override
  Future<LogSheet> build() => _repo.fetch(tripId);

  /// Pull-to-refresh. Keeps the old data on screen if it fails.
  Future<void> refresh() async {
    try {
      final fresh = await _repo.fetch(tripId);
      if (ref.mounted) state = AsyncData(fresh);
    } catch (e, st) {
      if (!ref.mounted) return;
      if (state.hasValue) {
        AppSnackbar.error(
          e is ApiException ? e.message : 'Could not refresh the log sheet.',
        );
      } else {
        state = AsyncError(e, st);
      }
    }
  }

  /// Saves a journey, then reloads the sheet so totals and ids come from the
  /// server. Throws ApiException on failure (the form shows it).
  Future<void> addJourney(JourneyEntry entry) async {
    await _repo.addJourney(entry);
    final fresh = await _repo.fetch(tripId);
    if (ref.mounted) state = AsyncData(fresh);
  }

  /// Deletes on the server, then removes it from the list on screen.
  Future<void> deleteJourney(String entryId) async {
    await _repo.deleteJourney(tripId, entryId);
    final current = state.value;
    if (current == null || !ref.mounted) return;
    state = AsyncData(
      current.copyWith(
        journeys: current.journeys.where((j) => j.id != entryId).toList(),
      ),
    );
  }
}

/// autoDispose: fresh data every time the Log Sheet screen opens.
final logSheetProvider = AsyncNotifierProvider.autoDispose
    .family<LogSheetNotifier, LogSheet, String>(
      LogSheetNotifier.new,
      retry: (_, _) => null,
    );
