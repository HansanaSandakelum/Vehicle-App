/// All API paths in one place. They are RELATIVE to AppConfig.apiBaseUrl
/// (which already ends in /api/v1), so '/driver/trips' becomes
/// https://vms.adeonatech.net/api/v1/driver/trips.
///
/// Source: the backend's API_DOCUMENTATION.md (VMS Backend API).
/// If the server changes a path, only this file needs to change.
class ApiEndpoints {
  ApiEndpoints._();

  // ---------------- Auth ----------------
  /// POST {username, password} → tokens + user.
  static const String login = '/auth/login';

  /// POST {refreshToken} → new tokens (used automatically after a 401).
  static const String refresh = '/auth/refresh';

  /// GET → the logged-in user. (Not used by the app yet.)
  static const String me = '/auth/me';

  // There is NO server-side logout: the app just deletes the token.

  // ---------------- Trips (driver) ----------------
  /// GET → driver's trips (active + history).
  static const String driverTrips = '/driver/trips';

  /// POST {start_odometer, location: {latitude, longitude}}.
  static String startTrip(String tripId) => '/driver/trips/$tripId/start';

  /// POST {end_odometer, location: {latitude, longitude}}.
  static String completeTrip(String tripId) => '/driver/trips/$tripId/end';

  // ---------------- Trip stops ----------------
  /// GET → the trip's recorded stops (oldest first).
  /// POST {name, arrived_at, latitude?, longitude?, accuracy_meters?,
  ///       odometer?, note?} — only while the trip is IN_PROGRESS.
  static String tripStops(String tripId) => '/driver/trips/$tripId/stops';

  /// DELETE one stop (only while the trip is IN_PROGRESS).
  static String tripStop(String tripId, String stopId) =>
      '/driver/trips/$tripId/stops/$stopId';

  // ---------------- Inspection ----------------
  /// GET → the trip's security check.  PUT → save it.
  static String securityCheck(String tripId) => '/trips/$tripId/security-check';

  // ---------------- Log sheet ----------------
  /// GET → digital log sheet.
  static String logSheet(String tripId) => '/trips/$tripId/log-sheet';

  /// POST {entryDate, journeyDetails, startMeter, endMeter}.
  static String logSheetEntries(String tripId) =>
      '/trips/$tripId/log-sheet/journeys';

  /// DELETE one journey entry.
  static String logSheetEntry(String tripId, String entryId) =>
      '/trips/$tripId/log-sheet/journeys/$entryId';

  // ---------------- Fuel / Expenses ----------------
  /// GET → the trip's fuel entries.
  /// POST multipart {litres, amount, fuel_station?, fill_type?, receipt?}.
  static String fuel(String tripId) => '/driver/trips/$tripId/fuel';

  /// GET → the trip's expenses with review status.
  /// POST multipart {category_id, amount, description?, receipts (≤5 files)}.
  static String expenses(String tripId) => '/driver/trips/$tripId/expenses';

  /// GET → expense categories ({id, name, ...}).
  static const String expenseCategories = '/driver/expense-categories';

  // ---------------- GPS ----------------
  /// POST {latitude, longitude, accuracy_meters?, speed_kmh?, heading_deg?}.
  static String gpsPing(String tripId) => '/driver/trips/$tripId/location';

  // ---------------- Notifications ----------------
  /// GET → the logged-in user's notifications.
  static const String notifications = '/notifications';

  /// PATCH → mark one notification as read.
  static String notificationRead(String id) => '/notifications/$id/read';
}
