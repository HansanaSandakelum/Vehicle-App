import 'package:intl/intl.dart';

/// Sri Lanka display formats used everywhere in the app:
/// dates dd/MM/yyyy, 12-hour time, LKR money, km distances.
class AppFormat {
  AppFormat._();

  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _time = DateFormat('hh:mm a');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy hh:mm a');
  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');
  static final NumberFormat _money = NumberFormat('#,##0.00');
  static final NumberFormat _number = NumberFormat('#,##0.##');

  /// 18/11/2026
  static String date(DateTime? d) => d == null ? '-' : _date.format(d);

  /// 08:30 AM
  static String time(DateTime? d) => d == null ? '-' : _time.format(d);

  /// 18/11/2026 08:30 AM
  static String dateTime(DateTime? d) => d == null ? '-' : _dateTime.format(d);

  /// 2026-11-18. The format SENT to the API (not shown to drivers).
  static String apiDate(DateTime d) => _apiDate.format(d);

  /// LKR 12,500.00
  static String lkr(num? amount) =>
      amount == null ? '-' : 'LKR ${_money.format(amount)}';

  /// 1,234.5 km
  static String km(num? value) =>
      value == null ? '-' : '${_number.format(value)} km';

  /// 45.5 L
  static String litres(num? value) =>
      value == null ? '-' : '${_number.format(value)} L';

  /// Odometer reading without unit: 125,430
  static String meter(num? value) =>
      value == null ? '-' : _number.format(value);
}
