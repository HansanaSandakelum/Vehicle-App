import '../../../../core/utils/json_parsers.dart';
import '../../../expenses/data/models/expense_entry.dart';
import '../../../fuel/data/models/fuel_entry.dart';
import 'journey_entry.dart';

/// The digital vehicle log sheet of one trip.
class LogSheet {
  LogSheet({
    required this.tripId,
    List<JourneyEntry> journeys = const [],
    this.fuel = const [],
    this.expenses = const [],
    this.driverName,
    this.vehicleNumber,
    this.vehicleModel,
    this.customerName,
  }) : journeys = _sorted(journeys);

  final String tripId;
  final List<JourneyEntry> journeys; // oldest first
  final List<FuelEntry> fuel;
  final List<ExpenseEntry> expenses;

  // Header info (null → the screen falls back to the trip's own data).
  final String? driverName;
  final String? vehicleNumber;
  final String? vehicleModel;
  final String? customerName;

  // ---- Totals ----
  // fold() = add up a list: start at 0, add each item's value.
  double get totalKm => journeys.fold(0, (sum, j) => sum + j.totalKm);
  double get totalFuelLitres => fuel.fold(0, (sum, f) => sum + f.litres);
  double get totalFuelCost => fuel.fold(0, (sum, f) => sum + f.totalCost);
  double get totalExpenses => expenses.fold(0, (sum, e) => sum + e.amount);

  /// Highest end meter so far, used to pre-fill the next entry's start.
  double? get lastEndMeter => journeys.isEmpty
      ? null
      : journeys.map((j) => j.endMeter).reduce((a, b) => a > b ? a : b);

  static List<JourneyEntry> _sorted(List<JourneyEntry> list) {
    final copy = [...list];
    copy.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.startMeter.compareTo(b.startMeter);
    });
    return List.unmodifiable(copy);
  }

  LogSheet copyWith({List<JourneyEntry>? journeys}) => LogSheet(
    tripId: tripId,
    journeys: journeys ?? this.journeys,
    fuel: fuel,
    expenses: expenses,
    driverName: driverName,
    vehicleNumber: vehicleNumber,
    vehicleModel: vehicleModel,
    customerName: customerName,
  );

  /// ⚠️ TODO(api): the GET log-sheet response shape is unknown. Accepts
  /// (with or without a "data" wrapper) lists named:
  ///   journeys | entries | meter_entries,  fuel | fuel_entries,
  ///   expenses | parking_expenses | incidental_expenses
  factory LogSheet.fromJson(dynamic body, {required String tripId}) {
    final data = Json.unwrap(body);
    if (data is! Map) return LogSheet(tripId: tripId);
    final m = Map<String, dynamic>.from(data);
    List<Map<String, dynamic>> first(List<String> keys) {
      for (final k in keys) {
        if (m[k] is List) return Json.list(m[k]);
      }
      return const [];
    }

    final trip = _sub(m, 'trip');
    return LogSheet(
      tripId: tripId,
      journeys: first([
        'journeys',
        'journeyEntries',
        'journey_entries',
        'entries',
        'meter_entries',
      ]).map((j) => JourneyEntry.fromJson(j, tripId: tripId)).toList(),
      fuel: first(['fuel', 'fuelEntries', 'fuel_entries'])
          .map((j) => FuelEntry.fromJson(j, tripId: tripId))
          .toList(),
      expenses: first(['expenses', 'parking_expenses', 'incidental_expenses'])
          .map((j) => ExpenseEntry.fromJson(j, tripId: tripId))
          .toList(),
      // The VMS server nests the header: {"trip": {"customerName",
      // "vehicle": {"registration_no", "make_model"}, "driver": {"name"}}}.
      driverName:
          Json.str(_sub(trip, 'driver')['name']) ?? Json.str(m['driver_name']),
      vehicleNumber:
          Json.str(_sub(trip, 'vehicle')['registration_no']) ??
          Json.str(m['vehicle_number']),
      vehicleModel:
          Json.str(_sub(trip, 'vehicle')['make_model']) ??
          Json.str(m['vehicle_model']),
      customerName:
          Json.str(trip['customerName']) ??
          Json.str(m['customer_name']) ??
          Json.str(m['client_name']),
    );
  }

  /// m[key] as a map, or an empty map.
  static Map<String, dynamic> _sub(Map<String, dynamic> m, String key) =>
      m[key] is Map ? Map<String, dynamic>.from(m[key] as Map) : const {};
}
