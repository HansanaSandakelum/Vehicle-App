import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../data/models/trip.dart';
import '../providers/trips_provider.dart';
import 'trip_card.dart';

/// One tab's list with pull-to-refresh, or an empty state.
class TripListView extends ConsumerWidget {
  const TripListView({
    super.key,
    required this.trips,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final List<Trip> trips;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // RefreshIndicator = the pull-down-to-refresh spinner.
    // It needs a scrollable child, even when the list is empty, so the
    // empty state is inside a ListView with AlwaysScrollableScrollPhysics.
    return RefreshIndicator(
      onRefresh: () => ref.read(tripsProvider.notifier).refresh(),
      child: trips.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 48),
                EmptyState(
                  icon: emptyIcon,
                  title: emptyTitle,
                  message: emptyMessage,
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.pagePadding,
                16,
                AppDimens.pagePadding,
                32,
              ),
              itemCount: trips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, index) => TripCard(trip: trips[index]),
            ),
    );
  }
}
