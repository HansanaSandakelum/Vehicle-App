import 'package:adeona_driver/features/expenses/data/models/expense_entry.dart';
import 'package:adeona_driver/features/expenses/data/repository/expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('category parsing', () {
    expect(
      ExpenseCategory.fromApi('HIGHWAY_TOLL'),
      ExpenseCategory.highwayToll,
    );
    expect(ExpenseCategory.fromApi('Parking Fee'), ExpenseCategory.parking);
    expect(
      ExpenseCategory.fromApi('Driver Allowance'),
      ExpenseCategory.driverAllowance,
    );
    expect(ExpenseCategory.fromApi('???'), ExpenseCategory.other);
    expect(ExpenseCategory.driverAllowance.expectsReceipt, isFalse);
  });

  test('status parsing', () {
    expect(ExpenseStatus.fromApi('APPROVED'), ExpenseStatus.approved);
    expect(ExpenseStatus.fromApi('declined'), ExpenseStatus.rejected);
    expect(ExpenseStatus.fromApi(null), ExpenseStatus.pending);
  });

  test('toFields and fromJson', () {
    const e = ExpenseEntry(
      tripId: '12',
      category: ExpenseCategory.parking,
      amount: 200,
    );
    expect(e.toFields(), {'amount': 200.0}); // no category id yet
    const withId = ExpenseEntry(
      tripId: '12',
      category: ExpenseCategory.parking,
      categoryId: '3',
      amount: 200,
      description: 'Kandy',
    );
    expect(withId.toFields(), {
      'category_id': 3,
      'amount': 200.0,
      'description': 'Kandy',
    });

    final parsed = ExpenseEntry.fromJson({
      'id': 5,
      'category': {'id': 1, 'name': 'Highway Toll'},
      'amount': '450.00',
      'receipts': ['https://x/1.jpg', 'https://x/2.jpg'],
      'status': 'approved',
    }, tripId: '12');
    expect(parsed.amount, 450);
    expect(parsed.receiptUrls.length, 2);
    expect(parsed.status, ExpenseStatus.approved);
    expect(parsed.categoryId, '1');
    expect(parsed.categoryLabel, 'Highway Toll');
    expect(parsed.category, ExpenseCategory.highwayToll);
  });

  test('mock save stores entry with progress', () async {
    final progress = <double>[];
    await MockExpenseRepository().saveExpense(
      const ExpenseEntry(
        tripId: '12',
        category: ExpenseCategory.parking,
        amount: 200,
      ),
      onProgress: progress.add,
    );
    expect(progress.last, 1.0);
    expect(MockExpenseStore.entries.last.id, isNotNull);
    expect(MockExpenseStore.entries.last.amount, 200);
  });

  test('expense categories from the server', () {
    final list = ExpenseCategoryOption.listFromResponse({
      'status': 'success',
      'data': [
        {'id': 1, 'name': 'Highway Toll'},
        {'id': 4, 'name': 'Driver Allowance'},
      ],
    });
    expect(list.length, 2);
    expect(list.first.id, '1');
    expect(list.last.kind, ExpenseCategory.driverAllowance);
    expect(ExpenseStatus.fromApi('ADJUSTED'), ExpenseStatus.adjusted);
  });
}
