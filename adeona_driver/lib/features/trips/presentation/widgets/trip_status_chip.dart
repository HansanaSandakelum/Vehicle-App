import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../data/models/trip_status.dart';

/// Maps a [TripStatus] to the right coloured chip.
class TripStatusChip extends StatelessWidget {
  const TripStatusChip(this.status, {super.key});

  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case TripStatus.assigned:
        return const StatusChip.assigned();
      case TripStatus.inProgress:
        return const StatusChip.inProgress();
      case TripStatus.completed:
        return const StatusChip.completed();
      case TripStatus.cancelled:
        return StatusChip(
          label: status.label,
          color: AppColors.error,
          background: AppColors.errorSoft,
        );
      case TripStatus.unknown:
        return StatusChip(
          label: status.label,
          color: AppColors.textSecondary,
          background: AppColors.inputFill,
        );
    }
  }
}
