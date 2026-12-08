import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/snackbars.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../inspection/data/models/inspection_result.dart';
import '../../../../inspection/presentation/providers/inspection_provider.dart';
import '../../../data/models/trip.dart';
import '../../../data/models/trip_status.dart';
import '../../providers/trip_stops_provider.dart';
import '../add_stop_sheet.dart';

enum _Step { done, current, todo }

/// Checklist of the trip:
/// Inspection → Trip started → Stops → Log sheet → Trip completed.
class TripProgressCard extends ConsumerWidget {
  const TripProgressCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspection = ref.watch(inspectionProvider(trip.id));
    final stops = ref.watch(tripStopsProvider(trip.id)).value;
    final live = trip.status == TripStatus.inProgress;
    final started =
        trip.startedAt != null || trip.status != TripStatus.assigned;
    final completed = trip.status == TripStatus.completed;

    // ---- Inspection ----
    final InspectionResult? check = inspection.value;
    final String inspectionText;
    final _Step inspectionStep;
    if (check == null) {
      inspectionText = inspection.hasError ? 'Tap to open' : 'Checking...';
      inspectionStep = started ? _Step.todo : _Step.current;
    } else if (check.isEmpty) {
      inspectionText = 'Not done yet';
      inspectionStep = started ? _Step.todo : _Step.current;
    } else if (check.isComplete) {
      inspectionText = check.faultCount == 0
          ? 'All ${InspectionResult.total} checks passed'
          : '${check.faultCount} '
                '${check.faultCount == 1 ? 'fault' : 'faults'} reported';
      inspectionStep = _Step.done;
    } else {
      inspectionText =
          '${check.checkedCount} of ${InspectionResult.total} checked';
      inspectionStep = _Step.current;
    }

    // ---- Stops ----
    final recorded = stops?.length;
    final planned = trip.waypoints.length;
    final nextPlanned = recorded != null && recorded < planned
        ? trip.waypoints[recorded]
        : null;
    final stopsText = recorded == null
        ? (started ? 'Loading...' : 'Recorded during the trip')
        : [
            planned > 0
                ? '$recorded of $planned planned'
                : '$recorded recorded',
            if (live && nextPlanned != null) 'Next: $nextPlanned',
          ].join(' · ');

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Trip progress',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          _StepRow(
            number: 1,
            step: inspectionStep,
            title: 'Vehicle inspection',
            subtitle: inspectionText,
            onTap: () => context.push(AppRoutes.inspection(trip.id)),
          ),
          _StepRow(
            number: 2,
            step: started ? _Step.done : _Step.todo,
            title: started
                ? 'Trip started · ${AppFormat.time(trip.startedAt)}'
                : 'Start the trip',
            subtitle: started
                ? 'Odometer ${AppFormat.km(trip.startMileage)}'
                : 'Use the Start Trip button below',
          ),
          _StepRow(
            number: 3,
            step: !started
                ? _Step.todo
                : live
                ? _Step.current
                : _Step.done,
            title: 'Stops',
            subtitle: stopsText,
            trailing: live
                ? OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    onPressed: () async {
                      if (await showAddStopSheet(context, trip)) {
                        AppSnackbar.success('Stop added');
                      }
                    },
                    child: const Text('Add stop'),
                  )
                : null,
          ),
          _StepRow(
            number: 4,
            step: completed ? _Step.done : _Step.todo,
            title: 'Log sheet',
            subtitle: 'Journey entries for the office',
            onTap: () => context.push(AppRoutes.logSheet(trip.id)),
          ),
          _StepRow(
            number: 5,
            step: completed ? _Step.done : _Step.todo,
            title: completed
                ? 'Trip completed · ${AppFormat.time(trip.completedAt)}'
                : 'Complete the trip',
            subtitle: completed
                ? '${AppFormat.km(trip.kmTravelled)} travelled'
                : 'Enter the end odometer when you finish',
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final int number;
  final _Step step;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final Widget marker = switch (step) {
      _Step.done => Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
      ),
      _Step.current => Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Text(
          '$number',
          style: text.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      _Step.todo => Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
        ),
      ),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            marker,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleSmall?.copyWith(
                      color: step == _Step.todo
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (onTap != null && trailing == null)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
