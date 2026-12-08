import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../gps/presentation/gps_actions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/pulse_dot.dart';
import '../../../gps/presentation/providers/gps_tracking_provider.dart';
import '../../data/models/trip.dart';

/// Teal banner at the top of Home while a trip is In Progress.
///   ● LIVE TRIP IN PROGRESS          [● 5-Min GPS Active]
///   TRIP-000012
///   → Kandy City Centre
class LiveTripBanner extends ConsumerWidget {
  const LiveTripBanner({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final gpsActive = ref.watch(gpsTrackingActiveProvider);
    final white70 = Colors.white.withValues(alpha: 0.75);

    return Material(
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: InkWell(
          onTap: () => context.push(AppRoutes.tripDetails(trip.id)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const PulseDot(color: Color(0xFFFCA5A5)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'LIVE TRIP IN PROGRESS',
                        style: text.labelSmall?.copyWith(
                          color: Colors.white,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Tap the badge: turn sharing on, or see when it last shared.
                    GestureDetector(
                      onTap: gpsActive
                          ? () => AppSnackbar.info(
                              'Sharing your location every '
                              '${AppConfig.gpsIntervalText}.',
                            )
                          : () => enableTracking(context, ref, trip),
                      child: _GpsBadge(active: gpsActive),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  trip.tripNumber,
                  style: text.titleLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.arrow_forward_rounded, size: 16, color: white70),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        trip.destination,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(color: white70),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: white70),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the REAL tracking state (from gpsTrackingActiveProvider).
class _GpsBadge extends StatelessWidget {
  const _GpsBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
            size: 13,
            color: active ? const Color(0xFF86EFAC) : Colors.white70,
          ),
          const SizedBox(width: 5),
          Text(
            active
                ? '${AppConfig.gpsIntervalLabel} GPS Active'
                : 'GPS Off · Tap',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
