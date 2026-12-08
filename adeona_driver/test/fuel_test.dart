import 'package:adeona_driver/core/utils/decimal_input_formatter.dart';
import 'package:adeona_driver/features/fuel/data/models/fuel_entry.dart';
import 'package:adeona_driver/features/fuel/data/repository/fuel_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const entry = FuelEntry(
    tripId: '12',
    fillType: FillType.openingFill,
    litres: 48,
    totalCost: 15000,
    stationName: 'Ceypetco Kadawatha',
  );

  test('rate per litre', () {
    expect(entry.ratePerLitre, closeTo(312.5, 0.001));
  });

  test('toFields uses the server field names', () {
    final f = entry.toFields();
    expect(f['fill_type'], 'OPENING_FILL');
    expect(f['litres'], 48);
    expect(f['amount'], 15000);
    expect(f['fuel_station'], 'Ceypetco Kadawatha');
    expect(f.containsKey('quantity_liters'), isFalse);
    expect(f.containsKey('total_cost'), isFalse);
  });

  test('mock save reports progress and stores the entry', () async {
    final progress = <double>[];
    await MockFuelRepository().saveFuel(entry, onProgress: progress.add);
    expect(progress.last, 1.0);
    expect(MockFuelStore.entries.last.id, isNotNull);
  });

  test('decimal formatter', () {
    final f = DecimalInputFormatter();
    TextEditingValue type(String old, String next) => f.formatEditUpdate(
      TextEditingValue(text: old),
      TextEditingValue(text: next),
    );
    expect(type('45', '45.2').text, '45.2');
    expect(type('45.25', '45.255').text, '45.25'); // max 2 decimals
    expect(type('45', '45a').text, '45'); // no letters
    expect(type('4', '4,5').text, '4.5'); // comma → dot
  });
}
