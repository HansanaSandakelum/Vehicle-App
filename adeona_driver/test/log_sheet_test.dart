import 'package:adeona_driver/features/log_sheet/data/models/journey_entry.dart';
import 'package:adeona_driver/features/log_sheet/data/models/log_sheet.dart';
import 'package:adeona_driver/features/log_sheet/data/repository/log_sheet_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  JourneyEntry j(String id, DateTime d, double s, double e) => JourneyEntry(
    id: id,
    tripId: '1',
    date: d,
    details: id,
    startMeter: s,
    endMeter: e,
  );

  test('journeys are sorted and totals add up', () {
    final sheet = LogSheet(
      tripId: '1',
      journeys: [
        j('b', DateTime(2026, 11, 18), 150, 200),
        j('a', DateTime(2026, 11, 17), 100, 150),
      ],
    );
    expect(sheet.journeys.first.id, 'a'); // oldest first
    expect(sheet.totalKm, 100);
    expect(sheet.lastEndMeter, 200);
  });

  test('journey toJson uses API date format', () {
    final json = j('x', DateTime(2026, 11, 3), 1.4, 2.6).toJson();
    expect(json['entryDate'], '2026-11-03');
    expect(json['journeyDetails'], 'x');
    expect(json['startMeter'], 1); // whole numbers only
    expect(json['endMeter'], 3);
  });

  test('fromJson accepts common shapes', () {
    final sheet = LogSheet.fromJson({
      'data': {
        'entries': [
          {
            'id': 1,
            'date': '2026-11-18',
            'journey_details': 'A→B',
            'start_meter': '100',
            'end_meter': 180,
          },
        ],
        'fuel_entries': [
          {'station': 'Ceypetco', 'litres': 40, 'amount': 12600},
        ],
        'parking_expenses': [
          {
            'location': 'Kandy',
            'amount': '200',
            'status': 'APPROVED',
            'category': 'parking',
          },
        ],
        'driver_name': 'Kasun',
      },
    }, tripId: '1');
    expect(sheet.totalKm, 80);
    expect(sheet.totalFuelCost, 12600);
    expect(sheet.fuel.single.ratePerLitre, 315);
    expect(sheet.expenses.single.place, 'Kandy');
    expect(sheet.driverName, 'Kasun');
  });

  test('mock: trip 11 has 2 journeys, add and delete work', () async {
    final repo = MockLogSheetRepository();
    final t11 = await repo.fetch('11');
    expect(t11.journeys.length, 2);
    expect(t11.totalKm, 318); // matches the trip's mileage
    expect(t11.fuel, isNotEmpty);

    await repo.addJourney(
      j('new', DateTime.now(), 125468, 125500).copyTrip('16'),
    );
    final t16 = await repo.fetch('16');
    expect(t16.journeys.single.totalKm, 32);

    await repo.deleteJourney('16', t16.journeys.single.id!);
    expect((await repo.fetch('16')).journeys, isEmpty);
  });
}

extension on JourneyEntry {
  JourneyEntry copyTrip(String tripId) => JourneyEntry(
    tripId: tripId,
    date: date,
    details: details,
    startMeter: startMeter,
    endMeter: endMeter,
  );
}
