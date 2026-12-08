import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../trips/data/models/trip.dart';
import '../../../trips/data/models/trip_status.dart';
import '../../../trips/presentation/providers/trips_provider.dart';
import '../../data/models/log_sheet.dart';
import '../providers/log_sheet_provider.dart';
import '../widgets/add_journey_sheet.dart';
import '../widgets/fuel_expense_sections.dart';
import '../widgets/journey_entries_section.dart';
import '../widgets/log_sheet_summary_grid.dart';

/// Digital Vehicle Log Sheet: summary, journeys, fuel, expenses.
/// Journeys can be added/deleted only while the trip is In Progress.
class LogSheetScreen extends ConsumerWidget {
  const LogSheetScreen({super.key, required this.tripId});

  final String tripId;

  Future<void> _openAddSheet(
    BuildContext context,
    WidgetRef ref,
    LogSheet sheet,
    Trip trip,
  ) async {
    final saved = await showAddJourneySheet(
      context,
      tripId: tripId,
      suggestedStartMeter: sheet.lastEndMeter ?? trip.startMileage,
      onSave: (entry) =>
          ref.read(logSheetProvider(tripId).notifier).addJourney(entry),
    );
    if (saved) AppSnackbar.success('Journey entry added');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripByIdProvider(tripId));
    final sheetAsync = ref.watch(logSheetProvider(tripId));
    final editable = trip?.status == TripStatus.inProgress;
    final sheet = sheetAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          trip == null ? 'Log Sheet' : 'Log Sheet · ${trip.tripNumber}',
        ),
      ),
      floatingActionButton: editable && sheet != null && trip != null
          ? FloatingActionButton.extended(
              onPressed: () => _openAddSheet(context, ref, sheet, trip),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add journey'),
            )
          : null,
      body: trip == null
          ? const Center(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Trip not found',
                message: 'Go back and open the trip again.',
              ),
            )
          : sheetAsync.when(
              loading: () => const LoadingView(message: 'Loading log sheet...'),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(logSheetProvider(tripId)),
              ),
              data: (sheet) => RefreshIndicator(
                onRefresh: () =>
                    ref.read(logSheetProvider(tripId).notifier).refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // Extra bottom padding so the floating button never covers rows.
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.pagePadding,
                    8,
                    AppDimens.pagePadding,
                    110,
                  ),
                  children: [
                    LogSheetSummaryGrid(
                      sheet: sheet,
                      trip: trip,
                      driverName: ref.watch(authProvider).driver?.name,
                    ),
                    const SizedBox(height: 24),
                    JourneyEntriesSection(
                      tripId: tripId,
                      journeys: sheet.journeys,
                      totalKm: sheet.totalKm,
                      editable: editable,
                    ),
                    const SizedBox(height: 14),
                    FuelEntriesSection(
                      entries: sheet.fuel,
                      total: sheet.totalFuelCost,
                    ),
                    const SizedBox(height: 24),
                    ExpenseEntriesSection(
                      entries: sheet.expenses,
                      total: sheet.totalExpenses,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
