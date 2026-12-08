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

  /// "Just now", "5 min ago", "3 h ago", "Yesterday", else 18/11/2026.
  static String ago(DateTime? d, {DateTime? now}) {
    if (d == null) return '-';
    final n = now ?? DateTime.now();
    final diff = n.difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24 && d.day == n.day) return '${diff.inHours} h ago';
    final yesterday = DateTime(n.year, n.month, n.day - 1);
    if (d.year == yesterday.year &&
        d.month == yesterday.month &&
        d.day == yesterday.day) {
      return 'Yesterday';
    }
    return date(d);
  }

  /// A length of time: "2h 14m", "45m", "3d 4h".
  static String duration(Duration d) {
    if (d.isNegative) d = Duration.zero;
    if (d.inDays >= 1) return '${d.inDays}d ${d.inHours % 24}h';
    if (d.inHours >= 1) return '${d.inHours}h ${d.inMinutes % 60}m';
    return '${d.inMinutes}m';
  }

  /// Odometer reading without unit: 125,430
  static String meter(num? value) =>
      value == null ? '-' : _number.format(value);
}
