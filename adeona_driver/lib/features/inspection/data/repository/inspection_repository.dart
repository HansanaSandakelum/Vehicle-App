import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/inspection_checkpoint.dart';
import '../models/inspection_result.dart';

/// Contract for loading and saving a trip's 16-point inspection.
abstract interface class InspectionRepository {
  /// Returns an EMPTY result if no inspection was done yet.
  Future<InspectionResult> fetch(String tripId);
  Future<InspectionResult> save(InspectionResult result);
}

/// REAL API: GET /trips/{id}/security-check, save = PUT to the same URL.
class ApiInspectionRepository implements InspectionRepository {
  ApiInspectionRepository(this._dio);
  final Dio _dio;

  @override
  Future<InspectionResult> fetch(String tripId) async {
    try {
      return await guardApi(() async {
        final res = await _dio.get<dynamic>(ApiEndpoints.securityCheck(tripId));
        return InspectionResult.fromJson(res.data, tripId: tripId);
      });
    } on ApiException catch (e) {
      // 404 = "no inspection yet" → start with a blank form.
      if (e.type == ApiErrorType.notFound) {
        return InspectionResult(tripId: tripId);
      }
      rethrow;
    }
  }

  @override
  Future<InspectionResult> save(InspectionResult result) => guardApi(() async {
    final res = await _dio.put<dynamic>(
      ApiEndpoints.securityCheck(result.tripId),
      data: result.toJson(),
    );
    final saved = InspectionResult.fromJson(res.data, tripId: result.tripId);
    // If the server doesn't echo the inspection back, keep what we sent.
    return saved.isEmpty ? result.copyWith(inspectedAt: DateTime.now()) : saved;
  });
}

/// SAMPLE data. Completed trips already have inspections; TRIP-000011 has
/// one fault so you can see how faults look.
class MockInspectionRepository implements InspectionRepository {
  @override
  Future<InspectionResult> fetch(String tripId) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    return MockInspectionStore.results[tripId] ??
        InspectionResult(tripId: tripId);
  }

  @override
  Future<InspectionResult> save(InspectionResult result) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    final saved = result.copyWith(inspectedAt: DateTime.now());
    MockInspectionStore.results[result.tripId] = saved;
    return saved;
  }
}

class MockInspectionStore {
  MockInspectionStore._();

  static Map<InspectionCheckpoint, bool> _allPass() => {
    for (final c in InspectionCheckpoint.values) c: true,
  };

  static final Map<String, InspectionResult> results = {
    '11': InspectionResult(
      tripId: '11',
      checks: _allPass()..[InspectionCheckpoint.spareWheel] = false,
      remarks: 'Spare tyre pressure low. Reported to workshop.',
      inspectedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      inspectedBy: 'Kasun Perera',
    ),
    for (final id in ['9', '7', '4'])
      id: InspectionResult(
        tripId: id,
        checks: _allPass(),
        inspectedBy: 'Kasun Perera',
      ),
  };
}

/// THE SWITCH between mock and real data.
final inspectionRepositoryProvider = Provider<InspectionRepository>((ref) {
  if (AppConfig.useMockData) return MockInspectionRepository();
  return ApiInspectionRepository(ref.read(dioProvider));
});
