import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/trip.dart';
import '../../data/models/trip_status.dart';
import 'route_timeline.dart';
import 'trip_status_chip.dart';

/// One trip in the list. Tap → Trip Details.
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, this.isNext = false});

  final Trip trip;

  /// The first upcoming trip: shows "Next · departs in 3h 20m".
  final bool isNext;

  String? get _nextLabel {
    final at = trip.departureAt;
    if (!isNext || trip.status != TripStatus.assigned || at == null) {
      return null;
    }
    final left = at.difference(DateTime.now());
    if (left.isNegative) return 'Next · due now';
    return 'Next · departs in ${AppFormat.duration(left)}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final next = _nextLabel;
    return AppCard(
      onTap: () => context.push(AppRoutes.tripDetails(trip.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (next != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.assignedBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                next,
                style: text.labelMedium?.copyWith(
                  color: AppColors.assigned,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  trip.tripNumber,
                  style: text.labelLarge?.copyWith(color: AppColors.primary),
                ),
              ),
              TripStatusChip(trip.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            trip.clientName,
            style: text.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          RouteTimeline(
            pickup: trip.pickupLocation,
            destination: trip.destination,
            waypoints: trip.waypoints,
            dense: true,
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: _Meta(
                  icon: Icons.calendar_today_rounded,
                  text:
                      '${AppFormat.date(trip.departureAt)} · ${AppFormat.time(trip.departureAt)}',
                ),
              ),
              const SizedBox(width: 12),
              const Spacer(),
              Flexible(
                child: _Meta(
                  icon: Icons.directions_car_rounded,
                  text: trip.vehicle.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small grey icon + text, e.g. 📅 18/11/2026 · 06:30 AM
class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
