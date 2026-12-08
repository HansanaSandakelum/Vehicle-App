import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/info_row.dart';
import '../../../data/models/trip.dart';
import '../route_timeline.dart';

/// Pickup → waypoints → destination + departure date and time.
class TripRouteCard extends StatelessWidget {
  const TripRouteCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RouteTimeline(
            pickup: trip.pickupLocation,
            destination: trip.destination,
            waypoints: trip.waypoints,
          ),
          const SizedBox(height: 12),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: InfoRow(
                  icon: Icons.calendar_today_rounded,
                  label: 'Departure date',
                  value: AppFormat.date(trip.departureAt),
                ),
              ),
              Expanded(
                child: InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Time',
                  value: AppFormat.time(trip.departureAt),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
