import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/app_notification.dart';
import '../../data/repository/notifications_repository.dart';

/// The driver's notifications (Alerts tab + the bell badge on Home).
class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  NotificationsRepository get _repo =>
      ref.read(notificationsRepositoryProvider);

  @override
  Future<List<AppNotification>> build() {
    final loggedIn = ref.watch(
      authProvider.select((s) => s.status == AuthStatus.authenticated),
    );
    ref.watch(authProvider.select((s) => s.driver?.id));
    if (!loggedIn) return Future.value(const <AppNotification>[]);
    return _repo.fetchAll();
  }

  /// Pull-to-refresh. Keeps the old list if it fails.
  Future<void> refresh() async {
    try {
      final fresh = await _repo.fetchAll();
      if (ref.mounted) state = AsyncData(fresh);
    } catch (e, st) {
      if (ref.mounted && !state.hasValue) state = AsyncError(e, st);
    }
  }

  /// Shows it as read straight away, then tells the server.
  /// If the server call fails it simply stays unread next time.
  Future<void> markRead(String id) async {
    final current = state.value;
    if (current == null) return;
    final target = current.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;
    state = AsyncData([
      for (final n in current) n.id == id ? n.markedRead() : n,
    ]);
    try {
      await _repo.markRead(id);
    } catch (_) {}
  }

  /// The API has no "mark all" endpoint, so mark each unread one.
  Future<void> markAllRead() async {
    final unread = (state.value ?? const <AppNotification>[])
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList();
    for (final id in unread) {
      await markRead(id);
    }
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
      retry: (_, _) => null,
    );

/// Number on the bell badge (0 while loading or on error).
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? const [];
  return list.where((n) => !n.isRead).length;
});
