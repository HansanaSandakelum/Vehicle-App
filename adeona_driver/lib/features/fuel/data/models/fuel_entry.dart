import '../../../../core/utils/json_parsers.dart';

/// "Fill Type" dropdown options.
// TODO(api): API docs list OPENING_FILL / ADDITIONAL only; confirm the
// server accepts ENDING_FILL.
enum FillType {
  additional('ADDITIONAL', 'Additional Fill'),
  ending('ENDING_FILL', 'Ending Fill');

  const FillType(this.apiValue, this.label);
  final String apiValue; // sent to the server
  final String label; // shown to the driver

  /// Anything that isn't an ending fill (incl. old OPENING_FILL records)
  /// is shown as Additional.
  static FillType fromApi(dynamic raw) {
    final s = (raw ?? '').toString().toLowerCase().replaceAll(
      RegExp('[^a-z]'),
      '',
    );
    return s.startsWith('end') ? ending : additional;
  }
}

/// One fuel fill-up on a trip.
/// Used both to SEND a new record and to SHOW saved records (Log Sheet).
class FuelEntry {
  const FuelEntry({
    required this.tripId,
    required this.fillType,
    required this.litres,
    required this.totalCost,
    this.id,
    this.stationName,
    this.slipPhotoPath,
    this.slipPhotoUrl,
    this.createdAt,
  });

  final String? id; // null until saved
  final String tripId;
  final FillType fillType;
  final String? stationName;
  final double litres;
  final double totalCost; // LKR
  final String? slipPhotoPath; // LOCAL file on the phone (before upload)
  final String? slipPhotoUrl; // URL on the server (after upload)
  final DateTime? createdAt;

  /// LKR per litre, e.g. 15,000 / 48 = 312.50
  double get ratePerLitre => litres <= 0 ? 0 : totalCost / litres;

  /// Text fields of the multipart POST /driver/trips/{id}/fuel
  /// (the photo is added separately as the file field "receipt").
  /// The server requires litres >= 0.1 and amount >= 0.1.
  Map<String, dynamic> toFields() {
    final fields = <String, dynamic>{
      'litres': litres,
      'amount': totalCost,
      'fuel_station': stationName,
      'fill_type': fillType.apiValue,
    };
    fields.removeWhere((_, value) => value == null || value == '');
    return fields;
  }

  /// Accepts the server's field names plus a few common alternatives.
  factory FuelEntry.fromJson(Map<String, dynamic> j, {String? tripId}) {
    return FuelEntry(
      id: Json.str(j['id']),
      tripId: Json.str(j['trip_id'] ?? j['tripId']) ?? tripId ?? '',
      fillType: FillType.fromApi(j['fill_type'] ?? j['fillType']),
      stationName:
          Json.str(j['fuel_station']) ??
          Json.str(j['fuelStation']) ??
          Json.str(j['station_name']) ??
          Json.str(j['station']),
      litres: Json.dbl(j['litres']) ?? Json.dbl(j['quantity_liters']) ?? 0,
      totalCost: Json.dbl(j['amount']) ?? Json.dbl(j['total_cost']) ?? 0,
      slipPhotoUrl:
          Json.str(j['receipt_url']) ??
          Json.str(j['receiptUrl']) ??
          Json.str(j['receipt']) ??
          Json.str(j['slip_photo_url']),
      createdAt: Json.date(j['created_at'] ?? j['createdAt'] ?? j['date']),
    );
  }

  FuelEntry copyWith({String? id, DateTime? createdAt}) => FuelEntry(
    id: id ?? this.id,
    tripId: tripId,
    fillType: fillType,
    litres: litres,
    totalCost: totalCost,
    stationName: stationName,
    slipPhotoPath: slipPhotoPath,
    slipPhotoUrl: slipPhotoUrl,
    createdAt: createdAt ?? this.createdAt,
  );

  /// A plain list, a single entry, or a list wrapped in
  /// {"items" | "fuel" | "fuel_entries" | "rows": [...]} (inside "data"),
  /// as GET /driver/trips/{id}/fuel may return.
  static List<FuelEntry> listFromResponse(dynamic body, String tripId) {
    var data = Json.unwrap(body);
    if (data is Map) {
      final inner =
          data['items'] ?? data['fuel'] ?? data['fuel_entries'] ?? data['rows'];
      // One entry object (has its own litres) instead of a list.
      data = inner ?? (data.containsKey('litres') ? [data] : null);
    }
    return Json.list(data)
        .map((j) => FuelEntry.fromJson(j, tripId: tripId))
        .toList();
  }
}
