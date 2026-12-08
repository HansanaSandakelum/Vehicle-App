import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Pill-shaped status label with a coloured dot, e.g. "● In Progress".
/// Use the named constructors for trip statuses, or the default one for
/// anything else (e.g. expense "Approved").
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    required this.background,
  });

  const StatusChip.assigned({super.key})
    : label = 'Assigned',
      color = AppColors.assigned,
      background = AppColors.assignedBg;

  const StatusChip.inProgress({super.key})
    : label = 'In Progress',
      color = AppColors.inProgress,
      background = AppColors.inProgressBg;

  const StatusChip.completed({super.key})
    : label = 'Completed',
      color = AppColors.completed,
      background = AppColors.completedBg;

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
