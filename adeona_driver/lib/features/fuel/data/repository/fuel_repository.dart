import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/upload_progress.dart';
import '../models/fuel_entry.dart';

/// Contract for saving fuel records.
abstract interface class FuelRepository {
  Future<void> saveFuel(FuelEntry entry, {UploadProgress? onProgress});

  /// GET /driver/trips/{id}/fuel → the trip's fill-ups.
  Future<List<FuelEntry>> fetchFuel(String tripId);
}

/// REAL API: multipart POST /driver/trips/{id}/fuel
/// (text fields + optional slip photo in the file field "receipt", max 10 MB).
class ApiFuelRepository implements FuelRepository {
  ApiFuelRepository(this._dio);
  final Dio _dio;

  @override
  Future<List<FuelEntry>> fetchFuel(String tripId) => guardApi(() async {
    final res = await _dio.get<dynamic>(ApiEndpoints.fuel(tripId));
    return FuelEntry.listFromResponse(res.data, tripId);
  });

  @override
  Future<void> saveFuel(FuelEntry entry, {UploadProgress? onProgress}) {
    return guardApi(() async {
      final photoPath = entry.slipPhotoPath;
      // FormData = "multipart/form-data", the format for sending files.
      final form = FormData.fromMap({
        ...entry.toFields(),
        if (photoPath != null)
          'receipt': await MultipartFile.fromFile(
            photoPath,
            filename: 'fuel_slip_${DateTime.now().millisecondsSinceEpoch}.jpg',
            contentType: DioMediaType('image', 'jpeg'),
          ),
      });
      await _dio.post<dynamic>(
        ApiEndpoints.fuel(entry.tripId),
        data: form,
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
    });
  }
}

/// SAMPLE: pretends to upload (with progress) and keeps the record in memory.
class MockFuelRepository implements FuelRepository {
  @override
  Future<List<FuelEntry>> fetchFuel(String tripId) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    return MockFuelStore.entries.where((f) => f.tripId == tripId).toList();
  }

  @override
  Future<void> saveFuel(FuelEntry entry, {UploadProgress? onProgress}) async {
    const steps = 5;
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(AppConfig.mockDelay ~/ steps);
      onProgress?.call(i / steps);
    }
    MockFuelStore.entries.add(
      entry.copyWith(
        id: 'f${MockFuelStore.entries.length + 1}',
        createdAt: DateTime.now(),
      ),
    );
  }
}

/// In-memory list of fuel records saved in mock mode (the Log Sheet in
/// Phase 7 will show them).
class MockFuelStore {
  MockFuelStore._();
  static final List<FuelEntry> entries = [
    FuelEntry(
      id: 'fs1',
      tripId: '12',
      fillType: FillType.additional,
      stationName: 'Ceypetco, Kadawatha',
      litres: 40,
      totalCost: 12600,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    FuelEntry(
      id: 'fs2',
      tripId: '11',
      fillType: FillType.ending,
      stationName: 'LIOC, Peradeniya Road, Kandy',
      litres: 45,
      totalCost: 14175,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
    ),
  ];
}

/// THE SWITCH between mock and real data.
final fuelRepositoryProvider = Provider<FuelRepository>((ref) {
  if (AppConfig.useMockData) return MockFuelRepository();
  return ApiFuelRepository(ref.read(dioProvider));
});

/// One trip's fuel entries: ref.watch(tripFuelProvider('12')).
/// autoDispose → fresh from the server each time a screen opens it.
/// Invalidate it after saving a new fill-up.
final tripFuelProvider = FutureProvider.autoDispose
    .family<List<FuelEntry>, String>(
      (ref, tripId) => ref.read(fuelRepositoryProvider).fetchFuel(tripId),
      retry: (_, _) => null,
    );
