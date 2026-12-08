import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/snackbars.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../data/models/trip.dart';
import '../../../data/models/trip_status.dart';
import '../../../data/models/trip_stop.dart';
import '../../providers/trip_stops_provider.dart';
import '../add_stop_sheet.dart';
import 'timeline_row.dart';

/// "Trip journey": Started → Stop 1 → Stop 2 → … → Completed,
/// with an "Add stop" button while the trip is In Progress.
class TripStopsCard extends ConsumerWidget {
  const TripStopsCard({super.key, required this.trip});

  final Trip trip;

  bool get _live => trip.status == TripStatus.inProgress;

  /// "07:20 AM" for today, otherwise "17/11/2026 07:20 AM".
  static String _when(DateTime? d) {
    if (d == null) return '-';
    final now = DateTime.now();
    final today =
        d.year == now.year && d.month == now.month && d.day == now.day;
    return today ? AppFormat.time(d) : AppFormat.dateTime(d);
  }

  static String _detail(DateTime? at, double? km) =>
      [_when(at), if (km != null) AppFormat.km(km)].join(' · ');

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    TripStop stop,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this stop?',
      message: '${stop.name}\n${_detail(stop.arrivedAt, stop.odometer)}',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(tripStopsProvider(trip.id).notifier).delete(stop.id!);
      AppSnackbar.success('Stop deleted');
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (_) {
      AppSnackbar.error('Could not delete the stop. Please try again.');
    }
  }

  Future<void> _add(BuildContext context) async {
    if (await showAddStopSheet(context, trip)) {
      AppSnackbar.success('Stop added');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stopsAsync = ref.watch(tripStopsProvider(trip.id));
    final stops = stopsAsync.value ?? const <TripStop>[];
    final started =
        trip.startedAt != null || trip.status != TripStatus.assigned;
    final completed = trip.status == TripStatus.completed;

    final rows = <Widget>[];
    if (started) {
      rows.add(
        TimelineRow(
          icon: Icons.play_circle_fill_rounded,
          color: AppColors.primary,
          title: 'Trip started',
          subtitle: _detail(trip.startedAt, trip.startMileage),
          isLast: stops.isEmpty && !completed,
        ),
      );
    }
    for (final (i, stop) in stops.indexed) {
      rows.add(
        TimelineRow(
          icon: Icons.location_on_rounded,
          color: AppColors.inProgress,
          title: stop.name,
          subtitle: _detail(stop.arrivedAt, stop.odometer),
          note: stop.note,
          isLast: i == stops.length - 1 && !completed,
          onDelete: _live && stop.id != null
              ? () => _delete(context, ref, stop)
              : null,
        ),
      );
    }
    if (completed) {
      rows.add(
        TimelineRow(
          icon: Icons.flag_circle_rounded,
          color: AppColors.success,
          title: 'Trip completed',
          subtitle: _detail(trip.completedAt, trip.endMileage),
          isLast: true,
        ),
      );
    }

    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Trip journey',
          trailing: stops.isEmpty
              ? null
              : '${stops.length} ${stops.length == 1 ? 'stop' : 'stops'}',
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!started)
                Text('Start the trip to record your stops.', style: muted),
              ...rows,
              if (stopsAsync.isLoading && stops.isEmpty && started)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              if (stopsAsync.hasError && !stopsAsync.isLoading)
                TextButton.icon(
                  onPressed: () => ref.invalidate(tripStopsProvider(trip.id)),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Could not load stops. Retry'),
                ),
              // The server accepts new stops only while the trip is live.
              if (_live) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    backgroundColor: AppColors.primarySoft,
                    side: BorderSide.none,
                  ),
                  onPressed: () => _add(context),
                  icon: const Icon(Icons.add_location_alt_rounded),
                  label: const Text('Add stop'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
