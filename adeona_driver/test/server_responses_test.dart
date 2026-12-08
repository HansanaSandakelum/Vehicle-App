// Real responses from the VMS server (trimmed), so we know the models read
// them correctly. If the server changes, paste the new response here.
import 'package:adeona_driver/features/auth/data/models/auth_session.dart';
import 'package:adeona_driver/features/expenses/data/models/expense_entry.dart';
import 'package:adeona_driver/features/fuel/data/models/fuel_entry.dart';
import 'package:adeona_driver/features/inspection/data/models/inspection_checkpoint.dart';
import 'package:adeona_driver/features/inspection/data/models/inspection_result.dart';
import 'package:adeona_driver/features/log_sheet/data/models/log_sheet.dart';
import 'package:adeona_driver/features/trips/data/models/trip.dart';
import 'package:adeona_driver/features/trips/data/models/trip_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('POST /auth/login', () {
    final s = AuthSession.fromJson({
      'status': 'success',
      'comment': 'Login successful',
      'data': {
        'user': {
          'id': 26,
          'username': 'gavesh',
          'fullName': 'Gavesh Perera',
          'phone': '123',
          'role': 'DRIVER',
          'roleId': 3,
        },
        'token': 'abc.def.ghi',
        'refreshToken': 'xyz',
      },
      'errCode': null,
      'sucCode': 200,
    });
    expect(s.token, 'abc.def.ghi');
    expect(s.driver.id, '26');
    expect(s.driver.name, 'Gavesh Perera');
    expect(s.driver.phone, '123');
  });

  test('GET /driver/trips', () {
    final trips = Trip.listFromResponse({
      'status': 'success',
      'data': {
        'items': [
          {
            'id': 12,
            'trip_no': 'TRIP-000012',
            'customer_name': 'Jetwing Travels',
            'customer_contact': '+94771234567',
            'pickup_location': 'Colombo Airport',
            'drop_location': 'Kandy Heritage Hotel',
            'start_datetime': '2026-11-11T02:30:00.000Z',
            'status': 'IN_PROGRESS',
            'start_odometer': 1000,
            'end_odometer': null,
            'trip_assignments': [
              {
                'id': 7,
                'vehicle': {
                  'id': 1,
                  'registration_no': 'WP-ND-8969',
                  'make_model': 'Ashok Leyland Viking',
                  'seat_capacity': 45,
                  'fuel_tank_capacity': '120.00',
                },
              },
            ],
          },
          {'id': 5, 'trip_no': 'TRIP-000005', 'status': 'COMPLETED'},
        ],
        'total': 2,
        'page': 1,
      },
    });
    expect(trips.length, 2);
    final t = trips.first;
    expect(t.tripNumber, 'TRIP-000012');
    expect(t.status, TripStatus.inProgress);
    expect(t.clientName, 'Jetwing Travels');
    expect(t.clientPhone, '+94771234567');
    expect(t.destination, 'Kandy Heritage Hotel');
    expect(t.departureAt, DateTime.utc(2026, 11, 11, 2, 30).toLocal());
    expect(t.startMileage, 1000);
    expect(t.vehicle.number, 'WP-ND-8969');
    expect(t.vehicle.model, 'Ashok Leyland Viking');
    expect(t.vehicle.passengerCapacity, 45);
    expect(t.vehicle.tankCapacityLitres, 120);
    expect(trips.last.status, TripStatus.completed);
  });

  group('GET /trips/{id}/security-check', () {
    Map<String, dynamic> body({required bool checked, bool oil = true}) => {
      'status': 'success',
      'data': {
        'id': 3,
        'tripId': 12,
        'driver': {'id': 156, 'name': 'gavesh'},
        'items': {
          'oilLevel': oil,
          'fuelLevel': true,
          'waterLevel': true,
          'battery': true,
          'bodyExterior': true,
          'lights': true,
          'tyreCondition': true,
          'spareWheel': true,
          'radioCassette': true,
          'interiorGlass': true,
          'paSystem': true,
          'wheelBrush': true,
          'wheelNuts': true,
          'jack': true,
          'fireExtinguisher': true,
          'umbrellas': true,
        },
        'remarks': null,
        'faultsRemarks': oil ? null : 'Oil low',
        'checkedByDriver': checked,
        'driverCheckedAt': checked ? '2026-11-17T05:00:00.000Z' : null,
        'checkedByOfficer': false,
      },
    };

    test('not checked yet → blank form', () {
      final r = InspectionResult.fromJson(body(checked: false), tripId: '12');
      expect(r.isEmpty, isTrue);
    });

    test('checked → all 16 keys are recognised', () {
      final r = InspectionResult.fromJson(
        body(checked: true, oil: false),
        tripId: '12',
      );
      expect(r.checkedCount, 16);
      expect(r.faultCount, 1);
      expect(r.checks[InspectionCheckpoint.oilLevel], isFalse);
      expect(r.remarks, 'Oil low');
      expect(r.inspectedAt, isNotNull);
    });

    test('save body uses the same keys with true/false', () {
      final json = const InspectionResult(
        tripId: '12',
        checks: {
          InspectionCheckpoint.batteryCondition: true,
          InspectionCheckpoint.jackHandle: false,
        },
      ).toJson();
      expect(json['items'], {'battery': true, 'jack': false});
    });
  });

  test('GET /trips/{id}/log-sheet', () {
    final sheet = LogSheet.fromJson({
      'status': 'success',
      'data': {
        'id': 4,
        'trip': {
          'customerName': 'Jetwing Travels',
          'vehicle': {
            'registration_no': 'WP-ND-8969',
            'make_model': 'Ashok Leyland Viking',
          },
          'driver': {'id': 156, 'name': 'gavesh'},
        },
        'journeyEntries': [
          {
            'id': 1,
            'entryDate': '2026-11-17',
            'journeyDetails': 'tes',
            'startMeter': 123,
            'endMeter': 1233,
          },
        ],
        'fuelEntries': [
          {
            'id': 15,
            'fill_type': 'ADDITIONAL',
            'fuel_station': 'test',
            'litres': '12.00',
            'amount': '10000.00',
            'created_at': '2026-11-17T05:35:01.000Z',
          },
        ],
        'expenses': [
          {
            'id': 9,
            'category_id': 1,
            'amount': '500.00',
            'expense_datetime': '2026-11-11T07:08:09.000Z',
            'description': 'Trip Out-of-Pocket Expense',
            'status': 'PENDING',
            'category': {'id': 1, 'code': 'PARKING', 'name': 'Parking Fees'},
            'receipts': [],
          },
        ],
      },
    }, tripId: '12');
    expect(sheet.journeys.single.details, 'tes');
    expect(sheet.journeys.single.totalKm, 1110);
    expect(sheet.fuel.single.fillType, FillType.additional);
    expect(sheet.fuel.single.stationName, 'test');
    expect(sheet.totalFuelCost, 10000);
    expect(sheet.expenses.single.categoryLabel, 'Parking Fees');
    expect(sheet.expenses.single.category, ExpenseCategory.parking);
    expect(sheet.driverName, 'gavesh');
    expect(sheet.vehicleNumber, 'WP-ND-8969');
    expect(sheet.customerName, 'Jetwing Travels');
  });

  test('GET /driver/expense-categories', () {
    final list = ExpenseCategoryOption.listFromResponse({
      'status': 'success',
      'data': [
        {'id': 1, 'code': 'PARKING', 'name': 'Parking Fees', 'is_active': 1},
        {'id': 2, 'code': 'TOLL', 'name': 'Expressway Tolls', 'is_active': 1},
        {
          'id': 3,
          'code': 'MEALS',
          'name': 'Driver Meals / Batta',
          'is_active': 1,
        },
        {
          'id': 4,
          'code': 'ACCOMMODATION',
          'name': 'Driver Accommodation',
          'is_active': 1,
        },
        {
          'id': 5,
          'code': 'REPAIRS',
          'name': 'Emergency Repairs / Puncture',
          'is_active': 1,
        },
        {
          'id': 6,
          'code': 'OTHER',
          'name': 'Other Incidental Expenses',
          'is_active': 1,
        },
        {'id': 7, 'code': 'OLD', 'name': 'Switched off', 'is_active': 0},
      ],
    });
    expect(list.length, 6); // inactive one skipped
    expect(list.map((c) => c.kind), ExpenseCategory.values);
    // Only "Other" makes the description required.
    expect(list.where((c) => c.kind == ExpenseCategory.other).single.id, '6');
    expect(list[2].kind.expectsReceipt, isFalse); // meals / batta
  });

  group('intermediate_locations (waypoints)', () {
    List<String> parse(dynamic raw) => Trip.fromJson({
      'id': 1,
      'status': 'ASSIGNED',
      'intermediate_locations': raw,
    }).waypoints;

    test('JSON list (as the web portal saves it)', () {
      expect(parse(['Pinnawala Elephant Orphanage', 'Sigiriya Rock']), [
        'Pinnawala Elephant Orphanage',
        'Sigiriya Rock',
      ]);
    });

    test('JSON-encoded string', () {
      expect(parse('["Pinnawala", "Cinnamon Grand, Colombo"]'), [
        'Pinnawala',
        'Cinnamon Grand, Colombo',
      ]);
    });

    test('list of objects', () {
      expect(
        parse([
          {'name': 'Kandy'},
          {'location': 'Matale'},
        ]),
        ['Kandy', 'Matale'],
      );
    });

    test('plain text = one stop (never split on commas)', () {
      expect(parse('Cinnamon Grand, Colombo'), ['Cinnamon Grand, Colombo']);
    });

    test('null, empty, blanks', () {
      expect(parse(null), isEmpty);
      expect(parse(''), isEmpty);
      expect(parse('[]'), isEmpty);
      expect(parse(['', '  ', 'Galle']), ['Galle']);
    });

    test('kept after starting the trip', () {
      final t = Trip.fromJson({
        'id': 1,
        'status': 'ASSIGNED',
        'intermediate_locations': ['Galle'],
      });
      expect(t.copyWith(status: TripStatus.inProgress).waypoints, ['Galle']);
    });
  });
}
