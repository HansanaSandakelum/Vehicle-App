import 'trip_status.dart';

/// Things a driver can do on a trip (buttons on Trip Details).
enum TripAction {
  start('Start Trip'),
  complete('Complete Trip'),
  fuel('Log Fuel'),
  expense('Expense'),
  inspection('Inspection'),
  logSheet('Log Sheet'),
  gpsPing('GPS Ping');

  const TripAction(this.label);
  final String label;

  /// Which buttons are shown for each status. Change the rules here only.
  ///
  /// - Assigned: START, inspection (vehicle-out check) + log sheet
  /// - In Progress: complete + everything else (stops are on Trip Details)
  /// - Completed: view inspection + log sheet only
  static Set<TripAction> allowedFor(TripStatus status) {
    switch (status) {
      case TripStatus.inProgress:
        return const {complete, fuel, expense, inspection, logSheet, gpsPing};
      case TripStatus.assigned:
        return const {start, inspection, logSheet};
      case TripStatus.completed:
        return const {inspection, logSheet};
      case TripStatus.cancelled:
      case TripStatus.unknown:
        return const {};
    }
  }
}
