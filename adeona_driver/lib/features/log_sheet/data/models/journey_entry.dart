import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/json_parsers.dart';

/// One journey line on the log sheet (odometer start → end).
class JourneyEntry {
  const JourneyEntry({
    required this.tripId,
    required this.date,
    required this.details,
    required this.startMeter,
    required this.endMeter,
    this.id,
  });

  final String? id; // null until saved
  final String tripId;
  final DateTime date;
  final String details; // e.g. "BIA → Kadawatha"
  final double startMeter;
  final double endMeter;

  double get totalKm => endMeter - startMeter;

  /// ⚠️ TODO(api): confirm field names for "add log sheet entry".
  /// Body for POST /trips/{id}/log-sheet/journeys.
  /// The server only accepts WHOLE-number meter readings.
  Map<String, dynamic> toJson() => {
    'entryDate': AppFormat.apiDate(date),
    'journeyDetails': details,
    'startMeter': startMeter.round(),
    'endMeter': endMeter.round(),
  };

  /// Accepts camelCase (as sent) and snake_case (Sequelize columns).
  factory JourneyEntry.fromJson(
    Map<String, dynamic> j, {
    required String tripId,
  }) {
    return JourneyEntry(
      id: Json.str(j['id']),
      tripId: Json.str(j['trip_id'] ?? j['tripId']) ?? tripId,
      date:
          Json.date(
            j['entryDate'] ?? j['entry_date'] ?? j['date'] ?? j['journey_date'],
          ) ??
          DateTime.now(),
      details:
          Json.str(j['journeyDetails']) ??
          Json.str(j['journey_details']) ??
          Json.str(j['details']) ??
          Json.str(j['description']) ??
          '-',
      startMeter:
          Json.dbl(j['startMeter']) ??
          Json.dbl(j['start_meter']) ??
          Json.dbl(j['start_mileage']) ??
          0,
      endMeter:
          Json.dbl(j['endMeter']) ??
          Json.dbl(j['end_meter']) ??
          Json.dbl(j['end_mileage']) ??
          0,
    );
  }
}
