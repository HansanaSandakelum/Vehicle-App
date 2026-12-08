import '../../../../core/utils/json_parsers.dart';

/// What a notification is about. Chooses its icon and colour.
enum NotificationKind {
  trip,
  expenseApproved,
  expenseRejected,
  expense,
  expiry,
  other,
}

/// One notification from GET /notifications.
///
/// ⚠️ TODO(api): the docs don't list the fields, so [fromJson] accepts
/// several common spellings. Check one real response and trim the extras.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    this.type,
    this.tripId,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final bool isRead;
  final String? type; // the server's type/category, e.g. "TRIP_ASSIGNED"
  final String? tripId; // opens that trip when tapped
  final DateTime? createdAt;

  NotificationKind get kind {
    final s = '${type ?? ''} $title'.toLowerCase();
    if (s.contains('expir') || s.contains('licen')) {
      return NotificationKind.expiry;
    }
    if (s.contains('expense')) {
      if (s.contains('reject')) return NotificationKind.expenseRejected;
      if (s.contains('approv')) return NotificationKind.expenseApproved;
      return NotificationKind.expense;
    }
    if (s.contains('trip') || s.contains('assign')) {
      return NotificationKind.trip;
    }
    return NotificationKind.other;
  }

  AppNotification markedRead() => AppNotification(
    id: id,
    title: title,
    message: message,
    isRead: true,
    type: type,
    tripId: tripId,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final extra = j['data'] is Map
        ? Map<String, dynamic>.from(j['data'] as Map)
        : j['meta'] is Map
        ? Map<String, dynamic>.from(j['meta'] as Map)
        : const <String, dynamic>{};
    final type = Json.str(j['type']) ?? Json.str(j['category']);
    final message =
        Json.str(j['message']) ??
        Json.str(j['body']) ??
        Json.str(j['content']) ??
        Json.str(j['description']) ??
        '';
    return AppNotification(
      id: Json.str(j['id']) ?? '',
      title:
          Json.str(j['title']) ??
          Json.str(j['subject']) ??
          _humanize(type) ??
          'Notification',
      message: message,
      isRead:
          Json.boolean(j['is_read'] ?? j['isRead'] ?? j['read']) ||
          j['read_at'] != null ||
          j['readAt'] != null,
      type: type,
      tripId:
          Json.str(j['trip_id'] ?? j['tripId']) ??
          Json.str(extra['trip_id'] ?? extra['tripId']),
      createdAt: Json.date(j['created_at'] ?? j['createdAt'] ?? j['sent_at']),
    );
  }

  /// "TRIP_ASSIGNED" → "Trip assigned".
  static String? _humanize(String? type) {
    if (type == null) return null;
    final words = type.replaceAll(RegExp('[_-]+'), ' ').trim().toLowerCase();
    if (words.isEmpty) return null;
    return words[0].toUpperCase() + words.substring(1);
  }

  /// A plain list, or {"items" | "notifications" | "rows": [...]}
  /// (inside "data"). Newest first.
  static List<AppNotification> listFromResponse(dynamic body) {
    var data = Json.unwrap(body);
    if (data is Map) {
      data = data['items'] ?? data['notifications'] ?? data['rows'];
    }
    final list = Json.list(data)
        .map(AppNotification.fromJson)
        .where((n) => n.id.isNotEmpty)
        .toList();
    list.sort((a, b) {
      if (a.createdAt == null || b.createdAt == null) return 0;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return list;
  }
}
