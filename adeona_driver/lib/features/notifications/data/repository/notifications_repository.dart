import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/app_notification.dart';

/// Contract for notifications.
abstract interface class NotificationsRepository {
  Future<List<AppNotification>> fetchAll();
  Future<void> markRead(String id);
}

/// REAL API: GET /notifications, PATCH /notifications/{id}/read.
class ApiNotificationsRepository implements NotificationsRepository {
  ApiNotificationsRepository(this._dio);
  final Dio _dio;

  @override
  Future<List<AppNotification>> fetchAll() => guardApi(() async {
    final res = await _dio.get<dynamic>(ApiEndpoints.notifications);
    return AppNotification.listFromResponse(res.data);
  });

  @override
  Future<void> markRead(String id) => guardApi(() async {
    await _dio.patch<dynamic>(ApiEndpoints.notificationRead(id));
  });
}

/// SAMPLE notifications kept in memory.
class MockNotificationsRepository implements NotificationsRepository {
  static final List<AppNotification> _items = [
    AppNotification(
      id: 'n1',
      title: 'New trip assigned',
      message: 'TRIP-000013 · Colombo → Galle. Check the trip for details.',
      isRead: false,
      type: 'TRIP_ASSIGNED',
      tripId: '13',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Expense adjusted',
      message: 'Driver accommodation: LKR 3,500 → 3,000 on TRIP-000011.',
      isRead: false,
      type: 'EXPENSE_REVIEWED',
      tripId: '11',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n3',
      title: 'Expense rejected',
      message: 'Driver meals / batta LKR 1,500 on TRIP-000011.',
      isRead: true,
      type: 'EXPENSE_REVIEWED',
      tripId: '11',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AppNotification(
      id: 'n4',
      title: 'Expense approved',
      message: 'Parking fees LKR 150 on TRIP-000011.',
      isRead: true,
      type: 'EXPENSE_REVIEWED',
      tripId: '11',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
  ];

  @override
  Future<List<AppNotification>> fetchAll() async {
    await Future<void>.delayed(AppConfig.mockDelay);
    return List.unmodifiable(_items);
  }

  @override
  Future<void> markRead(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final i = _items.indexWhere((n) => n.id == id);
    if (i >= 0) _items[i] = _items[i].markedRead();
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  if (AppConfig.useMockData) return MockNotificationsRepository();
  return ApiNotificationsRepository(ref.read(dioProvider));
});
