import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../expenses/data/repository/expense_repository.dart';
import '../../../fuel/data/repository/fuel_repository.dart';
import '../../../gps/presentation/widgets/gps_status_card.dart';
import '../../../inspection/presentation/providers/inspection_provider.dart';
import '../../data/models/trip.dart';
import '../../data/models/trip_status.dart';
import '../providers/trip_stops_provider.dart';
import '../providers/trips_provider.dart';
import '../widgets/details/trip_actions_section.dart';
import '../widgets/details/trip_header_card.dart';
import '../widgets/details/trip_mileage_card.dart';
import '../widgets/details/trip_money_card.dart';
import '../widgets/details/trip_progress_card.dart';
import '../widgets/details/trip_route_card.dart';
import '../widgets/details/trip_stops_card.dart';
import '../widgets/details/trip_vehicle_card.dart';
import '../widgets/trip_status_chip.dart';

/// Everything about one trip, with Start / Complete pinned at the bottom.
class TripDetailsScreen extends ConsumerWidget {
  const TripDetailsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsAsync = ref.watch(tripsProvider);
    final trip = tripsAsync.value?.where((t) => t.id == tripId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(trip?.tripNumber ?? 'Trip details'),
        actions: [
          if (trip != null) TripStatusChip(trip.status),
          const SizedBox(width: 16),
        ],
      ),
      bottomNavigationBar: trip == null
          ? null
          : TripPrimaryActionBar(trip: trip),
      body: tripsAsync.when(
        loading: () => const LoadingView(message: 'Loading trip...'),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(tripsProvider),
        ),
        data: (_) => trip == null
            ? const Center(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Trip not found',
                  message: 'This trip may have been removed or reassigned.',
                ),
              )
            : RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(inspectionProvider(tripId));
                  ref.invalidate(tripFuelProvider(tripId));
                  ref.invalidate(tripExpensesProvider(tripId));
                  await Future.wait([
                    ref.read(tripsProvider.notifier).refresh(),
                    ref.read(tripStopsProvider(tripId).notifier).refresh(),
                  ]);
                },
                child: _DetailsList(trip: trip),
              ),
      ),
    );
  }
}

class _DetailsList extends StatelessWidget {
  const _DetailsList({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final started =
        trip.status == TripStatus.inProgress ||
        trip.status == TripStatus.completed;
    const gap = SizedBox(height: 16);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppDimens.pagePadding,
        8,
        AppDimens.pagePadding,
        32,
      ),
      children: [
        TripHeaderCard(trip: trip),
        gap,
        if (trip.status != TripStatus.cancelled) ...[
          TripProgressCard(trip: trip),
          gap,
        ],
        TripActionsSection(trip: trip),
        gap,
        if (started) ...[TripMoneyCard(trip: trip), gap],
        if (trip.status == TripStatus.inProgress) ...[
          GpsStatusCard(trip: trip),
          gap,
        ],
        const SizedBox(height: 8),
        TripStopsCard(trip: trip),
        const SizedBox(height: 24),
        const SectionTitle('Route'),
        TripRouteCard(trip: trip),
        const SizedBox(height: 24),
        const SectionTitle('Mileage'),
        TripMileageCard(trip: trip),
        const SizedBox(height: 24),
        const SectionTitle('Vehicle'),
        TripVehicleCard(vehicle: trip.vehicle),
      ],
    );
  }
}
