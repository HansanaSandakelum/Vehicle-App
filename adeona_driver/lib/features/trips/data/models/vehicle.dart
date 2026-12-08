import '../../../../core/utils/json_parsers.dart';

/// The vehicle assigned to a trip.
///
/// ⚠️ TODO(api): key names are guesses; adjust [Vehicle.fromJson] only.
class Vehicle {
  const Vehicle({
    required this.number,
    this.id,
    this.model,
    this.passengerCapacity,
    this.tankCapacityLitres,
  });

  final String? id;
  final String number; // e.g. "CAB-4521"
  final String? model; // e.g. "Toyota KDH High Roof"
  final int? passengerCapacity;
  final double? tankCapacityLitres; // used to validate fuel entries (Phase 4)

  /// Works with a nested {"vehicle": {...}} object OR flat trip keys
  /// like "vehicle_number".
  factory Vehicle.fromJson(Map<String, dynamic> j) {
    return Vehicle(
      id: Json.str(j['vehicle_id']) ?? Json.str(j['id']),
      number:
          Json.str(j['vehicle_number']) ??
          Json.str(j['number']) ??
          Json.str(j['registration_no']) ??
          Json.str(j['plate_no']) ??
          '-',
      model:
          Json.str(j['make_model']) ??
          Json.str(j['vehicle_model']) ??
          Json.str(j['model']),
      passengerCapacity:
          Json.integer(j['seat_capacity']) ??
          Json.integer(j['passenger_capacity']) ??
          Json.integer(j['seating_capacity']) ??
          Json.integer(j['seats']),
      tankCapacityLitres:
          Json.dbl(j['tank_capacity']) ?? Json.dbl(j['fuel_tank_capacity']),
    );
  }
}
