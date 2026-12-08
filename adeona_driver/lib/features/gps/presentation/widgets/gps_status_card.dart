import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../trips/data/models/trip.dart';
import '../gps_actions.dart';
import '../providers/gps_tracking_provider.dart';

/// On Trip Details (In Progress trips): shows if live location sharing is
/// on, the last time a location was shared, and a "Turn on" button.
class GpsStatusCard extends ConsumerWidget {
  const GpsStatusCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gps = ref.watch(gpsTrackingProvider);
    final active = gps.isActive && gps.tripId == trip.id;
    final text = Theme.of(context).textTheme;

    final String subtitle;
    if (!active) {
      subtitle = 'Off. Tap "Turn on" so the office can follow this trip.';
    } else if (gps.lastError != null) {
      subtitle = gps.lastError!;
    } else if (gps.lastPingAt != null) {
      subtitle =
          'Every ${AppConfig.gpsIntervalText} · '
          'Last shared ${AppFormat.time(gps.lastPingAt)}';
    } else {
      subtitle = 'Getting your first location...';
    }

    return AppCard(
      color: active ? AppColors.successSoft : AppColors.warningSoft,
      child: Row(
        children: [
          Icon(
            active ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
            color: active ? AppColors.success : AppColors.warning,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active
                      ? 'Live location sharing on'
                      : 'Live location sharing off',
                  style: text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!active)
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => enableTracking(context, ref, trip),
              child: const Text('Turn on'),
            )
          else
            // Share the location right now (e.g. on arrival).
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => sendGpsPing(context, ref, trip),
              child: const Text('Send now'),
            ),
        ],
      ),
    );
  }
}
