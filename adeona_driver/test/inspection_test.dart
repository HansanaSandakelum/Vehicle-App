import 'package:adeona_driver/features/inspection/data/models/inspection_checkpoint.dart';
import 'package:adeona_driver/features/inspection/data/models/inspection_result.dart';
import 'package:adeona_driver/features/inspection/data/repository/inspection_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('there are exactly 16 checkpoints and keys are flexible', () {
    expect(InspectionCheckpoint.values.length, 16);
    expect(
      InspectionCheckpoint.fromKey('oilLevel'),
      InspectionCheckpoint.oilLevel,
    );
    expect(
      InspectionCheckpoint.fromKey('Lights & Indicators'),
      InspectionCheckpoint.lightsIndicators,
    );
    expect(
      InspectionCheckpoint.fromKey('P.A. System'),
      InspectionCheckpoint.paSystem,
    );
    expect(InspectionCheckpoint.fromKey('nonsense'), isNull);
  });

  test('parse map shape with wrapper', () {
    final r = InspectionResult.fromJson({
      'data': {
        'checks': {
          'oil_level': 'PASS',
          'spare_wheel': 'FAIL',
          'fuelLevel': true,
        },
        'remarks': 'Spare flat',
      },
    }, tripId: '12');
    expect(r.checkedCount, 3);
    expect(r.faultCount, 1);
    expect(r.remarks, 'Spare flat');
    expect(r.isComplete, isFalse);
  });

  test('parse list shape and flat shape', () {
    final list = InspectionResult.fromJson({
      'items': [
        {'name': 'Wheel Nuts', 'status': 'ok'},
        {'key': 'jack_handle', 'result': 'fail'},
      ],
    }, tripId: '1');
    expect(list.checks[InspectionCheckpoint.wheelNuts], true);
    expect(list.checks[InspectionCheckpoint.jackHandle], false);

    final flat = InspectionResult.fromJson({
      'battery_condition': 1,
      'remarks': 'x',
    }, tripId: '1');
    expect(flat.checks[InspectionCheckpoint.batteryCondition], true);
  });

  test('empty / 404-style body gives an empty result', () {
    expect(InspectionResult.fromJson(null, tripId: '1').isEmpty, isTrue);
  });

  test('toJson sends items + faultsRemarks', () {
    final json = const InspectionResult(
      tripId: '1',
      checks: {
        InspectionCheckpoint.oilLevel: true,
        InspectionCheckpoint.wheelBrush: false,
      },
    ).toJson();
    expect(json['items'], {'oilLevel': true, 'wheelBrush': false});
    expect(json.containsKey('faultsRemarks'), isTrue);
  });

  test('mock: completed trip 11 has one fault, trip 12 is blank', () async {
    final repo = MockInspectionRepository();
    final t11 = await repo.fetch('11');
    expect(t11.isComplete, isTrue);
    expect(t11.faultCount, 1);
    expect((await repo.fetch('12')).isEmpty, isTrue);
  });
}
