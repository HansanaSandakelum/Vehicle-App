import 'package:adeona_driver/core/network/api_exception.dart';
import 'package:adeona_driver/features/trips/data/mock/mock_trips.dart';
import 'package:adeona_driver/features/trips/data/models/trip.dart';
import 'package:adeona_driver/features/trips/data/models/trip_status.dart';
import 'package:adeona_driver/features/trips/data/repository/trips_repository.dart';
import 'package:adeona_driver/features/trips/presentation/widgets/complete_trip_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('end odometer validation', () {
    expect(validateEndOdometer('', 125430), isNotNull);
    expect(validateEndOdometer('125000', 125430), contains('less than'));
    expect(validateEndOdometer('125430', 125430), isNull); // equal is allowed
    expect(validateEndOdometer('125545', 125430), isNull);
    expect(validateEndOdometer('50', null), isNull); // no start known
  });

  test('mock complete updates status and mileage', () async {
    final repo = MockTripsRepository();
    await repo.completeTrip('12', endMileage: 125545);
    final t = (await repo.fetchMyTrips()).firstWhere((t) => t.id == '12');
    expect(t.status, TripStatus.completed);
    expect(t.endMileage, 125545);
    expect(t.kmTravelled, 115);
    // No live trip any more → GPS auto-sync will stop tracking.
    expect(MockTripStore.trips.liveTrip, isNull);
  });

  test('completing an unknown trip fails clearly', () {
    expect(
      MockTripsRepository().completeTrip('999', endMileage: 1),
      throwsA(isA<ApiException>()),
    );
  });
}
