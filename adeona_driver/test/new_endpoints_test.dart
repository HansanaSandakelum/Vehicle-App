import 'package:adeona_driver/core/network/token_refresher.dart';
import 'package:adeona_driver/core/utils/formatters.dart';
import 'package:adeona_driver/features/auth/data/models/auth_session.dart';
import 'package:adeona_driver/features/expenses/data/models/expense_entry.dart';
import 'package:adeona_driver/features/fuel/data/models/fuel_entry.dart';
import 'package:adeona_driver/features/notifications/data/models/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TokenPair reads flat and nested tokens', () {
    final flat = TokenPair.fromBody({
      'data': {'accessToken': 'a1', 'refreshToken': 'r1'},
    });
    expect(flat?.accessToken, 'a1');
    expect(flat?.refreshToken, 'r1');

    final nested = TokenPair.fromBody({
      'status': 'success',
      'data': {
        'tokens': {'access_token': 'a2', 'refresh_token': 'r2'},
      },
    });
    expect(nested?.accessToken, 'a2');
    expect(nested?.refreshToken, 'r2');

    expect(TokenPair.fromBody({'data': {}}), isNull);
  });

  test('login keeps the refresh token', () {
    final s = AuthSession.fromJson({
      'data': {
        'tokens': {'accessToken': 'a', 'refreshToken': 'r'},
        'user': {'id': 1, 'name': 'Kasun'},
      },
    });
    expect(s.token, 'a');
    expect(s.refreshToken, 'r');
  });

  test('expense review: adjusted amount and comment', () {
    final list = ExpenseEntry.listFromResponse({
      'status': 'success',
      'data': [
        {
          'id': 7,
          'amount': '1500',
          'status': 'ADJUSTED',
          'approved_amount': '1100',
          'reviewer_comment': 'Company rate',
          'category': {'id': 3, 'code': 'MEALS', 'name': 'Meals'},
        },
        {'id': 8, 'amount': 500, 'status': 'REJECTED'},
        {'id': 9, 'amount': 200, 'status': 'PENDING'},
      ],
    }, '12');
    expect(list.length, 3);
    expect(list[0].status, ExpenseStatus.adjusted);
    expect(list[0].approvedAmount, 1100);
    expect(list[0].reviewerComment, 'Company rate');
    expect(list[0].payableAmount, 1100);
    expect(list[1].payableAmount, 0);
    expect(list[2].payableAmount, 0);
    expect(list[0].tripId, '12');
  });

  test('fuel list: wrapped list or a single object', () {
    expect(
      FuelEntry.listFromResponse({
        'data': {
          'items': [
            {'id': 1, 'litres': '40', 'amount': '12600'},
          ],
        },
      }, '12').single.litres,
      40,
    );
    expect(
      FuelEntry.listFromResponse({
        'data': {'id': 2, 'litres': 10, 'amount': 3000},
      }, '12').single.totalCost,
      3000,
    );
    expect(FuelEntry.listFromResponse({'data': null}, '12'), isEmpty);
  });

  test('notifications parsing, read state and kind', () {
    final list = AppNotification.listFromResponse({
      'data': {
        'items': [
          {
            'id': 1,
            'type': 'TRIP_ASSIGNED',
            'message': 'TRIP-1 assigned',
            'is_read': false,
            'created_at': '2026-12-01T08:00:00Z',
            'data': {'trip_id': 5},
          },
          {
            'id': 2,
            'title': 'Expense rejected',
            'body': 'Meals',
            'read_at': '2026-12-02T08:00:00Z',
            'created_at': '2026-12-02T08:00:00Z',
          },
        ],
      },
    });
    expect(list.first.id, '2'); // newest first
    expect(list.first.isRead, isTrue);
    expect(list.first.kind, NotificationKind.expenseRejected);
    final trip = list.last;
    expect(trip.title, 'Trip assigned');
    expect(trip.isRead, isFalse);
    expect(trip.tripId, '5');
    expect(trip.kind, NotificationKind.trip);
    expect(trip.markedRead().isRead, isTrue);
  });

  test('ago and duration formats', () {
    final now = DateTime(2026, 12, 8, 12);
    expect(
      AppFormat.ago(now.subtract(const Duration(seconds: 20)), now: now),
      'Just now',
    );
    expect(
      AppFormat.ago(now.subtract(const Duration(minutes: 5)), now: now),
      '5 min ago',
    );
    expect(
      AppFormat.ago(now.subtract(const Duration(hours: 3)), now: now),
      '3 h ago',
    );
    expect(AppFormat.ago(DateTime(2026, 12, 7, 20), now: now), 'Yesterday');
    expect(AppFormat.duration(const Duration(hours: 2, minutes: 14)), '2h 14m');
    expect(AppFormat.duration(const Duration(minutes: 45)), '45m');
  });
}
