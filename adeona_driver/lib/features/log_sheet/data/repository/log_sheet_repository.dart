import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../expenses/data/repository/expense_repository.dart';
import '../../../fuel/data/repository/fuel_repository.dart';
import '../mock/mock_log_sheet_store.dart';
import '../models/journey_entry.dart';
import '../models/log_sheet.dart';

/// Contract for the digital log sheet.
abstract interface class LogSheetRepository {
  Future<LogSheet> fetch(String tripId);
  Future<void> addJourney(JourneyEntry entry);
  Future<void> deleteJourney(String tripId, String entryId);
}

/// REAL API.
/// ✅ GET  /trips/{id}/log-sheet
/// ⚠️ TODO(api): POST /trips/{id}/log-sheet/entries and
///               DELETE /trips/{id}/log-sheet/entries/{entryId}
class ApiLogSheetRepository implements LogSheetRepository {
  ApiLogSheetRepository(this._dio);
  final Dio _dio;

  @override
  Future<LogSheet> fetch(String tripId) => guardApi(() async {
    final res = await _dio.get<dynamic>(ApiEndpoints.logSheet(tripId));
    return LogSheet.fromJson(res.data, tripId: tripId);
  });

  @override
  Future<void> addJourney(JourneyEntry entry) => guardApi(() async {
    await _dio.post<dynamic>(
      ApiEndpoints.logSheetEntries(entry.tripId),
      data: entry.toJson(),
    );
  });

  @override
  Future<void> deleteJourney(String tripId, String entryId) =>
      guardApi(() async {
        await _dio.delete<dynamic>(ApiEndpoints.logSheetEntry(tripId, entryId));
      });
}

/// SAMPLE data: journeys from [MockLogSheetStore], plus the fuel and
/// expenses saved in mock mode (Phases 4 and 5).
class MockLogSheetRepository implements LogSheetRepository {
  @override
  Future<LogSheet> fetch(String tripId) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    return LogSheet(
      tripId: tripId,
      journeys: MockLogSheetStore.journeys[tripId] ?? const [],
      fuel: MockFuelStore.entries.where((f) => f.tripId == tripId).toList(),
      expenses: MockExpenseStore.entries
          .where((e) => e.tripId == tripId)
          .toList(),
    );
  }

  @override
  Future<void> addJourney(JourneyEntry entry) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    final list = MockLogSheetStore.journeys.putIfAbsent(entry.tripId, () => []);
    list.add(
      JourneyEntry(
        id: 'j${DateTime.now().millisecondsSinceEpoch}',
        tripId: entry.tripId,
        date: entry.date,
        details: entry.details,
        startMeter: entry.startMeter,
        endMeter: entry.endMeter,
      ),
    );
  }

  @override
  Future<void> deleteJourney(String tripId, String entryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    MockLogSheetStore.journeys[tripId]?.removeWhere((j) => j.id == entryId);
  }
}

/// THE SWITCH between mock and real data.
final logSheetRepositoryProvider = Provider<LogSheetRepository>((ref) {
  if (AppConfig.useMockData) return MockLogSheetRepository();
  return ApiLogSheetRepository(ref.read(dioProvider));
});
