import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';

/// Big status at the top:
///  ✔ "All 16 checkpoints verified"  (green)
///  ⚠ "2 faults reported"            (red)
///  ⏳ "10 of 16 checked"             (amber)
/// + progress bar + "Mark remaining as PASS" shortcut.
class InspectionSummaryCard extends StatelessWidget {
  const InspectionSummaryCard({
    super.key,
    required this.checked,
    required this.faults,
    required this.total,
    this.onMarkRemainingPass,
  });

  final int checked;
  final int faults;
  final int total;
  final VoidCallback? onMarkRemainingPass; // null = hide the button

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final complete = checked == total;

    final (
      Color color,
      Color soft,
      IconData icon,
      String title,
      String subtitle,
    ) = switch ((faults > 0, complete)) {
      (true, _) => (
        AppColors.error,
        AppColors.errorSoft,
        Icons.report_problem_rounded,
        '$faults ${faults == 1 ? 'fault' : 'faults'} reported',
        complete
            ? 'All $total checked. See the remarks below.'
            : '$checked of $total checked',
      ),
      (false, true) => (
        AppColors.success,
        AppColors.successSoft,
        Icons.verified_rounded,
        'All $total checkpoints verified',
        'No faults found. The vehicle is ready.',
      ),
      (false, false) => (
        AppColors.warning,
        AppColors.warningSoft,
        Icons.pending_actions_rounded,
        '$checked of $total checked',
        'Tap each checkpoint to mark it PASS or FAIL.',
      ),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: checked / total,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: color,
            backgroundColor: AppColors.inputFill,
          ),
          if (onMarkRemainingPass != null) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onMarkRemainingPass,
                icon: const Icon(Icons.done_all_rounded, size: 20),
                label: const Text('Mark remaining as PASS'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
