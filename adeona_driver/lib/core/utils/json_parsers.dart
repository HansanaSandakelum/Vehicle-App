/// Small, forgiving helpers for reading JSON in our plain Dart models.
///
/// Why? APIs often send numbers as strings ("12.5"), ids as ints or strings,
/// and nulls where you don't expect them. These helpers never crash; they
/// return null (or a default) instead.
class Json {
  Json._();

  static String? str(dynamic v) {
    if (v == null) return null;
    final s = v.toString();
    return s.isEmpty ? null : s;
  }

  static int? integer(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? double.tryParse(v.toString())?.toInt();
  }

  static double? dbl(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().replaceAll(',', ''));
  }

  static bool boolean(dynamic v, {bool fallback = false}) {
    if (v == null) return fallback;
    if (v is bool) return v;
    final s = v.toString().toLowerCase();
    if (['true', '1', 'yes', 'pass', 'ok'].contains(s)) return true;
    if (['false', '0', 'no', 'fail'].contains(s)) return false;
    return fallback;
  }

  /// Parses ISO-8601 strings like "2026-11-18T08:30:00Z" into LOCAL time.
  static DateTime? date(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString())?.toLocal();
  }

  static List<Map<String, dynamic>> list(dynamic v) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  /// ⚠️ TODO(api): many APIs wrap results like {"success":true,"data":{...}}.
  /// This returns the inner "data" if present, otherwise the body itself,
  /// so models work with BOTH shapes until we know yours.
  static dynamic unwrap(dynamic body) {
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }
}
