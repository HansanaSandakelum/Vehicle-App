import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/upload_progress.dart';
import '../models/expense_entry.dart';

/// Contract for expenses.
abstract interface class ExpenseRepository {
  /// The categories the driver can choose from (decided by the server).
  Future<List<ExpenseCategoryOption>> fetchCategories();

  Future<void> saveExpense(ExpenseEntry entry, {UploadProgress? onProgress});

  /// The trip's expenses with the office's review status.
  Future<List<ExpenseEntry>> fetchExpenses(String tripId);
}

/// REAL API:
///  GET  /driver/expense-categories
///  GET  /driver/trips/{id}/expenses
///  POST /driver/trips/{id}/expenses  (multipart, up to 5 "receipts" files,
///       images or PDF, 10 MB each)
class ApiExpenseRepository implements ExpenseRepository {
  ApiExpenseRepository(this._dio);
  final Dio _dio;

  @override
  Future<List<ExpenseEntry>> fetchExpenses(String tripId) => guardApi(() async {
    final res = await _dio.get<dynamic>(ApiEndpoints.expenses(tripId));
    return ExpenseEntry.listFromResponse(res.data, tripId);
  });

  @override
  Future<List<ExpenseCategoryOption>> fetchCategories() => guardApi(() async {
    final res = await _dio.get<dynamic>(ApiEndpoints.expenseCategories);
    return ExpenseCategoryOption.listFromResponse(res.data);
  });

  @override
  Future<void> saveExpense(ExpenseEntry entry, {UploadProgress? onProgress}) {
    return guardApi(() async {
      final form = FormData.fromMap(entry.toFields());
      final stamp = DateTime.now().millisecondsSinceEpoch;
      // .indexed gives (index, value) pairs: (0, path), (1, path), ...
      for (final (i, path) in entry.receiptPaths.indexed) {
        form.files.add(
          MapEntry(
            'receipts',
            await MultipartFile.fromFile(
              path,
              filename: 'receipt_${i + 1}_$stamp.jpg',
              contentType: DioMediaType('image', 'jpeg'),
            ),
          ),
        );
      }
      await _dio.post<dynamic>(
        ApiEndpoints.expenses(entry.tripId),
        data: form,
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
    });
  }
}

/// SAMPLE: pretends to upload (with progress) and keeps the record in memory.
class MockExpenseRepository implements ExpenseRepository {
  /// Sample categories: same ids, codes and names as the real server.
  @override
  Future<List<ExpenseCategoryOption>> fetchCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return [
      for (final (i, c) in ExpenseCategory.values.indexed)
        ExpenseCategoryOption(id: '${i + 1}', code: c.apiValue, name: c.label),
    ];
  }

  @override
  Future<List<ExpenseEntry>> fetchExpenses(String tripId) async {
    await Future<void>.delayed(AppConfig.mockDelay);
    return MockExpenseStore.entries.where((e) => e.tripId == tripId).toList();
  }

  @override
  Future<void> saveExpense(
    ExpenseEntry entry, {
    UploadProgress? onProgress,
  }) async {
    // More photos = a bit longer, so you can see the progress move.
    final steps = 4 + entry.receiptPaths.length;
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      onProgress?.call(i / steps);
    }
    MockExpenseStore.entries.add(
      entry.copyWith(
        id: 'e${MockExpenseStore.entries.length + 1}',
        createdAt: DateTime.now(),
      ),
    );
  }
}

/// Expenses saved in mock mode (the Log Sheet in Phase 7 shows them).
class MockExpenseStore {
  MockExpenseStore._();
  static final List<ExpenseEntry> entries = [
    ExpenseEntry(
      id: 'es1',
      tripId: '12',
      category: ExpenseCategory.highwayToll,
      amount: 400,
      place: 'Katunayake Expressway',
      description: 'Toll at Peliyagoda exit',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ExpenseEntry(
      id: 'es2',
      tripId: '11',
      category: ExpenseCategory.parking,
      amount: 150,
      place: 'Nuwara Eliya Town',
      description: 'Parking near Gregory Lake',
      status: ExpenseStatus.approved,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ExpenseEntry(
      id: 'es3',
      tripId: '11',
      category: ExpenseCategory.driverAllowance,
      amount: 1500,
      description: 'Night-out allowance',
      status: ExpenseStatus.rejected,
      reviewerComment: 'Batta is paid with the crew settlement.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ExpenseEntry(
      id: 'es4',
      tripId: '11',
      category: ExpenseCategory.accommodation,
      amount: 3500,
      description: 'Room for the night, Nuwara Eliya',
      status: ExpenseStatus.adjusted,
      approvedAmount: 3000,
      reviewerComment: 'Company rate is LKR 3,000 per night.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];
}

/// THE SWITCH between mock and real data.
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  if (AppConfig.useMockData) return MockExpenseRepository();
  return ApiExpenseRepository(ref.read(dioProvider));
});

/// The expense categories, loaded once and kept while the app runs.
/// Use `ref.invalidate(expenseCategoriesProvider)` to reload (e.g. Retry).
final expenseCategoriesProvider = FutureProvider<List<ExpenseCategoryOption>>(
  (ref) => ref.read(expenseRepositoryProvider).fetchCategories(),
);

/// One trip's expenses with review status: ref.watch(tripExpensesProvider('12')).
/// autoDispose → fresh from the server each time a screen opens it.
/// Invalidate it after saving a new expense.
final tripExpensesProvider = FutureProvider.autoDispose
    .family<List<ExpenseEntry>, String>(
      (ref, tripId) =>
          ref.read(expenseRepositoryProvider).fetchExpenses(tripId),
      retry: (_, _) => null,
    );
