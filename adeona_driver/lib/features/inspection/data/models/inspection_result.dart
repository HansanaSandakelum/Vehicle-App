import '../../../../core/utils/json_parsers.dart';
import 'inspection_checkpoint.dart';

/// The inspection of one trip's vehicle.
///
/// [checks]: true = PASS, false = FAIL. A checkpoint that is MISSING from
/// the map has not been checked yet.
class InspectionResult {
  const InspectionResult({
    required this.tripId,
    this.checks = const {},
    this.remarks,
    this.inspectedAt,
    this.inspectedBy,
  });

  final String tripId;
  final Map<InspectionCheckpoint, bool> checks;
  final String? remarks; // "Faults Reported / Officer Remarks"
  final DateTime? inspectedAt;
  final String? inspectedBy;

  static int get total => InspectionCheckpoint.values.length; // 16

  bool get isEmpty => checks.isEmpty;
  int get checkedCount => checks.length;
  int get faultCount => checks.values.where((passed) => !passed).length;
  bool get isComplete => checkedCount == total;

  /// Body for PUT /trips/{id}/security-check (same shape the server returns):
  /// {"items": {"oilLevel": true, "battery": false, ...},
  ///  "faultsRemarks": "...", "checkedByDriver": true}
  Map<String, dynamic> toJson() => {
    'items': {for (final e in checks.entries) e.key.key: e.value},
    'faultsRemarks': remarks,
    'checkedByDriver': true,
  };

  /// Server response (inside "data"):
  ///   {"items": {"oilLevel": true, ...}, "faultsRemarks": null,
  ///    "checkedByDriver": false, "checkedByOfficer": false, ...}
  /// The server returns every item as true even when NOBODY has checked
  /// the vehicle yet, so when neither checkedByDriver nor checkedByOfficer
  /// is true the inspection counts as "not done" (blank form).
  /// Also accepts {"checks": {...}} and [{"key", "status"}] lists.
  factory InspectionResult.fromJson(dynamic body, {required String tripId}) {
    final data = Json.unwrap(body);
    if (data is! Map) return InspectionResult(tripId: tripId);
    final map = Map<String, dynamic>.from(data);

    final hasFlags =
        map.containsKey('checkedByDriver') ||
        map.containsKey('checkedByOfficer');
    final done =
        Json.boolean(map['checkedByDriver']) ||
        Json.boolean(map['checkedByOfficer']);
    if (hasFlags && !done) return InspectionResult(tripId: tripId);

    final checks = <InspectionCheckpoint, bool>{};
    final source =
        map['checks'] ??
        map['items'] ??
        map['checkpoints'] ??
        map['results'] ??
        map;

    if (source is Map) {
      source.forEach((key, value) {
        final checkpoint = InspectionCheckpoint.fromKey(key.toString());
        final state = _parseState(value);
        if (checkpoint != null && state != null) checks[checkpoint] = state;
      });
    } else if (source is List) {
      for (final item in Json.list(source)) {
        final name = Json.str(
          item['key'] ?? item['item'] ?? item['name'] ?? item['checkpoint'],
        );
        final checkpoint = name == null
            ? null
            : InspectionCheckpoint.fromKey(name);
        final state = _parseState(
          item['status'] ?? item['result'] ?? item['value'] ?? item['passed'],
        );
        if (checkpoint != null && state != null) checks[checkpoint] = state;
      }
    }

    return InspectionResult(
      tripId: tripId,
      checks: checks,
      remarks: Json.str(
        map['faultsRemarks'] ??
            map['faults_remarks'] ??
            map['remarks'] ??
            map['faults_reported'] ??
            map['officer_remarks'],
      ),
      inspectedAt: Json.date(
        map['driverCheckedAt'] ??
            map['officerCheckedAt'] ??
            map['inspected_at'] ??
            map['updated_at'] ??
            map['created_at'],
      ),
      inspectedBy: Json.str(
        map['inspected_by'] ??
            map['officer_name'] ??
            (map['driver'] is Map ? (map['driver'] as Map)['name'] : null),
      ),
    );
  }

  /// "PASS"/true/"ok" → true, "FAIL"/false → false, anything else → null.
  static bool? _parseState(dynamic value) {
    if (value is bool) return value;
    final s = (value ?? '').toString().trim().toLowerCase();
    if (const [
      'pass',
      'passed',
      'ok',
      'good',
      'yes',
      'true',
      '1',
    ].contains(s)) {
      return true;
    }
    if (const [
      'fail',
      'failed',
      'fault',
      'bad',
      'no',
      'false',
      '0',
    ].contains(s)) {
      return false;
    }
    return null;
  }

  InspectionResult copyWith({DateTime? inspectedAt}) => InspectionResult(
    tripId: tripId,
    checks: checks,
    remarks: remarks,
    inspectedAt: inspectedAt ?? this.inspectedAt,
    inspectedBy: inspectedBy,
  );
}
