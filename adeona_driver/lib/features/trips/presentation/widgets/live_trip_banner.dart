import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/widgets/pulse_dot.dart';
import '../../../expenses/data/repository/expense_repository.dart';
import '../../../fuel/data/repository/fuel_repository.dart';
import '../../../gps/presentation/gps_actions.dart';
import '../../../gps/presentation/providers/gps_tracking_provider.dart';
import '../../data/models/trip.dart';
import '../providers/trip_stops_provider.dart';

/// Dark teal card at the top of Home while a trip is In Progress:
/// trip number, route, time on the road, stops, money spent, GPS status.
class LiveTripBanner extends ConsumerWidget {
  const LiveTripBanner({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final gps = ref.watch(gpsTrackingProvider);
    final gpsActive = gps.isActive && gps.tripId == trip.id;
    final stops = ref.watch(tripStopsProvider(trip.id)).value;
    final fuel = ref.watch(tripFuelProvider(trip.id)).value;
    final expenses = ref.watch(tripExpensesProvider(trip.id)).value;
    final spent = fuel == null || expenses == null
        ? null
        : fuel.fold<double>(0, (s, f) => s + f.totalCost) +
              expenses.fold<double>(0, (s, e) => s + e.amount);
    final white = Colors.white.withValues(alpha: 0.82);

    return Material(
      color: AppColors.primaryDark,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard + 2),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.tripDetails(trip.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const PulseDot(color: Color(0xFFFCA5A5)),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE TRIP',
                    style: text.labelSmall?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // The badge shrinks (with "…") on narrow phones.
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _GpsBadge(
                        active: gpsActive,
                        lastPingAt: gps.lastPingAt,
                        onTap: gpsActive
                            ? () => AppSnackbar.info(
                                'Sharing your location every '
                                '${AppConfig.gpsIntervalText}.',
                              )
                            : () => enableTracking(context, ref, trip),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                trip.tripNumber,
                style: text.titleLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                '${trip.pickupLocation} → ${trip.destination}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(color: white),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Stat(
                    value: trip.startedAt == null
                        ? '-'
                        : AppFormat.duration(
                            DateTime.now().difference(trip.startedAt!),
                          ),
                    label: 'on the road',
                  ),
                  const SizedBox(width: 8),
                  _Stat(
                    value: stops == null
                        ? '-'
                        : trip.waypoints.isEmpty
                        ? '${stops.length}'
                        : '${stops.length} of ${trip.waypoints.length}',
                    label: 'stops',
                  ),
                  const SizedBox(width: 8),
                  _Stat(
                    value: spent == null ? '-' : AppFormat.meter(spent),
                    label: '${AppConfig.currency} spent',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => context.push(AppRoutes.tripDetails(trip.id)),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.chevron_right_rounded),
                label: const Text('Open trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: text.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GpsBadge extends StatelessWidget {
  const _GpsBadge({
    required this.active,
    required this.lastPingAt,
    required this.onTap,
  });

  final bool active;
  final DateTime? lastPingAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = !active
        ? 'GPS off · Tap to turn on'
        : lastPingAt == null
        ? 'GPS on'
        : 'GPS on · sent ${AppFormat.ago(lastPingAt)}';
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                size: 14,
                color: active ? const Color(0xFF86EFAC) : Colors.white,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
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
