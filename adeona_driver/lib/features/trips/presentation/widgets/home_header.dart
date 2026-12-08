import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/driver.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import 'refresh_trips_button.dart';

/// "Good morning, / Kasun" + refresh button + alerts bell (with badge).
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.driver});

  final Driver? driver;

  String _greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning,';
    if (now.hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final unread = ref.watch(unreadNotificationsCountProvider);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(DateTime.now()),
                style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(driver?.firstName ?? 'Driver', style: text.headlineSmall),
            ],
          ),
        ),
        const RefreshTripsButton(),
        const SizedBox(width: 10),
        IconButton(
          tooltip: unread > 0 ? 'Alerts, $unread unread' : 'Alerts',
          onPressed: () => context.go(AppRoutes.alerts),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
            fixedSize: const Size(48, 48),
          ),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text('$unread'),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
