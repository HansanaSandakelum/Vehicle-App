import '../../../../core/utils/json_parsers.dart';

/// The built-in expense KINDS, matching the server's category codes
/// (GET /driver/expense-categories → {"id", "code", "name"}), in the
/// server's id order. The server's list is what the driver sees; the kind
/// only drives app rules (receipt expected? description required?).
enum ExpenseCategory {
  parking('PARKING', 'Parking Fees'),
  highwayToll('TOLL', 'Expressway Tolls'),
  driverAllowance('MEALS', 'Driver Meals / Batta'),
  accommodation('ACCOMMODATION', 'Driver Accommodation'),
  minorRepair('REPAIRS', 'Emergency Repairs / Puncture'),
  other('OTHER', 'Other Incidental Expenses');

  const ExpenseCategory(this.apiValue, this.label);
  final String apiValue; // the server's "code"
  final String label;

  /// Meals / batta usually have no paper receipt; everything else should.
  bool get expectsReceipt => this != driverAllowance;

  /// From a code ("TOLL") or a name ("Expressway Tolls").
  static ExpenseCategory fromApi(dynamic raw) {
    final s = (raw ?? '').toString().toLowerCase().replaceAll(
      RegExp('[^a-z]'),
      '',
    );
    for (final c in values) {
      if (c.apiValue.toLowerCase() == s) return c;
    }
    if (s.contains('toll')) return highwayToll;
    if (s.contains('park')) return parking;
    if (s.contains('repair') || s.contains('puncture')) return minorRepair;
    if (s.contains('allowance') || s.contains('meal') || s.contains('batta')) {
      return driverAllowance;
    }
    if (s.contains('accommodation') || s.contains('hotel')) {
      return accommodation;
    }
    return other;
  }
}

/// Office approval state (shown on the Log Sheet in Phase 7).
enum ExpenseStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected');

  const ExpenseStatus(this.label);
  final String label;

  static ExpenseStatus fromApi(dynamic raw) {
    final s = (raw ?? '').toString().toLowerCase();
    // The office can approve with a changed amount ("ADJUSTED").
    if (s.startsWith('approv') || s.startsWith('adjust')) return approved;
    if (s.startsWith('reject') || s.startsWith('declin')) return rejected;
    return pending;
  }
}

/// One expense category from GET /driver/expense-categories.
/// The server decides the list; the app sends the chosen [id] as
/// "category_id" when saving an expense.
class ExpenseCategoryOption {
  const ExpenseCategoryOption({
    required this.id,
    required this.name,
    this.code,
  });

  final String id;
  final String name; // shown to the driver, e.g. "Parking Fees"
  final String? code; // e.g. "PARKING"

  /// The built-in kind (used for "needs a receipt?" and "needs a
  /// description?" rules): from the code, else guessed from the name.
  ExpenseCategory get kind => ExpenseCategory.fromApi(code ?? name);

  factory ExpenseCategoryOption.fromJson(Map<String, dynamic> j) {
    return ExpenseCategoryOption(
      id: Json.str(j['id'] ?? j['category_id']) ?? '',
      code: Json.str(j['code']),
      name:
          Json.str(j['name']) ??
          Json.str(j['category_name']) ??
          Json.str(j['label']) ??
          Json.str(j['title']) ??
          'Category',
    );
  }

  /// Plain list, {"items": [...]} or {"categories": [...]} (inside "data").
  static List<ExpenseCategoryOption> listFromResponse(dynamic body) {
    var data = Json.unwrap(body);
    if (data is Map) data = data['items'] ?? data['categories'] ?? data['rows'];
    return Json.list(data)
        // Skip categories the office has switched off ("is_active": 0).
        .where((j) => Json.boolean(j['is_active'], fallback: true))
        .map(ExpenseCategoryOption.fromJson)
        .where((c) => c.id.isNotEmpty)
        .toList();
  }

  // Two options are equal when their ids match (needed by the dropdown).
  @override
  bool operator ==(Object other) =>
      other is ExpenseCategoryOption && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One expense on a trip, with 0–5 receipt photos.
class ExpenseEntry {
  const ExpenseEntry({
    required this.tripId,
    required this.category,
    required this.amount,
    this.id,
    this.categoryId,
    this.categoryName,
    this.description,
    this.place,
    this.receiptPaths = const [],
    this.receiptUrls = const [],
    this.status = ExpenseStatus.pending,
    this.createdAt,
  });

  final String? id;
  final String tripId;
  final ExpenseCategory category; // built-in kind (rules + fallback label)
  final String? categoryId; // the server's category id (sent when saving)
  final String? categoryName; // the server's category name (shown)
  final double amount; // LKR
  final String? description;
  final String? place; // where (e.g. "Kandy City Centre"), from the server
  final List<String> receiptPaths; // LOCAL files (before upload)
  final List<String> receiptUrls; // server URLs (after upload)
  final ExpenseStatus status;
  final DateTime? createdAt;

  /// Name to show: the server's name if known, else the built-in label.
  String get categoryLabel => categoryName ?? category.label;

  /// Text fields of the multipart POST /driver/trips/{id}/expenses
  /// (receipt photos are added separately as "receipts" files).
  /// The server wants category_id as an integer and amount > 0.
  Map<String, dynamic> toFields() {
    final fields = <String, dynamic>{
      'category_id': int.tryParse(categoryId ?? '') ?? categoryId,
      'amount': amount,
      'description': description,
    };
    fields.removeWhere((_, value) => value == null || value == '');
    return fields;
  }

  /// Accepts {"category": {"id", "name"}} or flat category_id/category_name.
  factory ExpenseEntry.fromJson(Map<String, dynamic> j, {String? tripId}) {
    final cat = j['category'] ?? j['expenseCategory'] ?? j['expense_category'];
    final catMap = cat is Map ? Map<String, dynamic>.from(cat) : null;
    final catName =
        Json.str(catMap?['name']) ??
        Json.str(j['category_name']) ??
        Json.str(j['categoryName']) ??
        (cat is String ? cat : null);
    final urls = j['receipts'] ?? j['receipt_urls'] ?? j['receiptUrls'];
    return ExpenseEntry(
      id: Json.str(j['id']),
      tripId: Json.str(j['trip_id'] ?? j['tripId']) ?? tripId ?? '',
      category: ExpenseCategory.fromApi(Json.str(catMap?['code']) ?? catName),
      categoryId:
          Json.str(catMap?['id']) ??
          Json.str(j['category_id'] ?? j['categoryId']),
      categoryName: catName,
      amount: Json.dbl(j['amount']) ?? 0,
      description: Json.str(j['description']) ?? Json.str(j['purpose']),
      place: Json.str(j['place']) ?? Json.str(j['location']),
      receiptUrls: _urls(urls),
      status: ExpenseStatus.fromApi(j['status']),
      createdAt: Json.date(
        j['expense_datetime'] ?? j['created_at'] ?? j['createdAt'] ?? j['date'],
      ),
    );
  }

  /// Receipts may be plain URL strings or objects like {"url": ".."}.
  static List<String> _urls(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map)
          ?Json.str(e['url'] ?? e['file_url'] ?? e['fileUrl'] ?? e['path'])
        else
          ?Json.str(e),
    ];
  }

  ExpenseEntry copyWith({String? id, DateTime? createdAt}) => ExpenseEntry(
    id: id ?? this.id,
    tripId: tripId,
    category: category,
    categoryId: categoryId,
    categoryName: categoryName,
    amount: amount,
    description: description,
    place: place,
    receiptPaths: receiptPaths,
    receiptUrls: receiptUrls,
    status: status,
    createdAt: createdAt ?? this.createdAt,
  );
}
