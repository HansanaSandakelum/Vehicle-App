import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/trip.dart';
import 'home_tab_bar.dart';
import 'live_trip_banner.dart';
import 'trip_list_view.dart';

/// Live banner (if a trip is running) + the two tabs and their lists.
class TripsTabsView extends StatelessWidget {
  const TripsTabsView({super.key, required this.trips});

  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    final active = trips.active;
    final history = trips.history;
    final live = trips.liveTrip;
    const side = AppDimens.pagePadding;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          if (live != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(side, 16, side, 0),
              child: LiveTripBanner(trip: live),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(side, 16, side, 0),
            child: HomeTabBar(
              activeCount: active.length,
              historyCount: history.length,
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                TripListView(
                  trips: active,
                  emptyIcon: Icons.event_available_rounded,
                  emptyTitle: 'No active trips',
                  emptyMessage: 'New trips assigned to you will appear here. Pull down to refresh.',
                ),
                TripListView(
                  trips: history,
                  emptyIcon: Icons.history_rounded,
                  emptyTitle: 'No trip history yet',
                  emptyMessage: 'Your completed trips will be listed here.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
