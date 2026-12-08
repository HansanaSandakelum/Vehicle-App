import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_title.dart';
import '../../data/models/app_notification.dart';
import '../providers/notifications_provider.dart';

/// Alerts tab: new trips, expense reviews, expiry warnings.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
              child: const Text('Mark all read'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(message: 'Loading alerts...'),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 48),
                    EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'No alerts',
                      message:
                          'New trips and expense reviews will show up here.',
                    ),
                  ],
                )
              : _List(items: items),
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items});

  final List<AppNotification> items;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    bool isToday(AppNotification n) =>
        n.createdAt != null &&
        n.createdAt!.year == now.year &&
        n.createdAt!.month == now.month &&
        n.createdAt!.day == now.day;
    final today = items.where(isToday).toList();
    final earlier = items.where((n) => !isToday(n)).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppDimens.pagePadding,
        8,
        AppDimens.pagePadding,
        32,
      ),
      children: [
        for (final (title, group) in [('Today', today), ('Earlier', earlier)])
          if (group.isNotEmpty) ...[
            SectionTitle(title),
            for (final n in group) ...[
              _NotificationTile(n),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile(this.n);

  final AppNotification n;

  static (IconData, Color, Color) _look(NotificationKind kind) =>
      switch (kind) {
        NotificationKind.trip => (
          Icons.event_available_rounded,
          AppColors.assigned,
          AppColors.assignedBg,
        ),
        NotificationKind.expenseApproved => (
          Icons.check_circle_outline_rounded,
          AppColors.completed,
          AppColors.completedBg,
        ),
        NotificationKind.expenseRejected => (
          Icons.cancel_outlined,
          AppColors.error,
          AppColors.errorSoft,
        ),
        NotificationKind.expense => (
          Icons.receipt_long_rounded,
          AppColors.assigned,
          AppColors.assignedBg,
        ),
        NotificationKind.expiry => (
          Icons.warning_amber_rounded,
          AppColors.warning,
          AppColors.warningSoft,
        ),
        NotificationKind.other => (
          Icons.notifications_none_rounded,
          AppColors.primary,
          AppColors.primarySoft,
        ),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final (icon, color, bg) = _look(n.kind);
    final radius = BorderRadius.circular(AppDimens.radiusCard);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: n.isRead
              ? AppColors.border
              : AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ref.read(notificationsProvider.notifier).markRead(n.id);
          if (n.tripId != null) context.push(AppRoutes.tripDetails(n.tripId!));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: text.titleSmall?.copyWith(
                        fontWeight: n.isRead
                            ? FontWeight.w500
                            : FontWeight.w600,
                      ),
                    ),
                    if (n.message.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        n.message,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      AppFormat.ago(n.createdAt),
                      style: text.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!n.isRead)
                Semantics(
                  label: 'Unread',
                  child: Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(top: 6, left: 8),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
