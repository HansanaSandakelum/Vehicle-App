import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../data/models/expense_entry.dart';

/// Coloured pill for an expense's review status.
class ExpenseStatusChip extends StatelessWidget {
  const ExpenseStatusChip(this.status, {super.key});

  final ExpenseStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (status) {
      ExpenseStatus.approved => (AppColors.completed, AppColors.completedBg),
      ExpenseStatus.adjusted => (AppColors.assigned, AppColors.assignedBg),
      ExpenseStatus.rejected => (AppColors.error, AppColors.errorSoft),
      ExpenseStatus.pending => (AppColors.inProgress, AppColors.inProgressBg),
    };
    return StatusChip(
      label: status.label,
      color: color,
      background: background,
    );
  }
}
