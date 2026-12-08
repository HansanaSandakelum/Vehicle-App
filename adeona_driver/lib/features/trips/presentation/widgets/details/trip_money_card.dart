import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../expenses/data/models/expense_entry.dart';
import '../../../../expenses/data/repository/expense_repository.dart';
import '../../../../fuel/data/repository/fuel_repository.dart';
import '../../../data/models/trip.dart';

/// Fuel | Expenses totals. Tap → Fuel & expenses screen.
class TripMoneyCard extends ConsumerWidget {
  const TripMoneyCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final fuel = ref.watch(tripFuelProvider(trip.id)).value;
    final expenses = ref.watch(tripExpensesProvider(trip.id)).value;
    final pending = expenses
        ?.where((e) => e.status == ExpenseStatus.pending)
        .length;

    Widget half(String label, String value, {Widget? badge}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                value,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              ?badge,
            ],
          ),
        ],
      ),
    );

    return AppCard(
      onTap: () => context.push(AppRoutes.money(trip.id)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          half(
            'Fuel',
            fuel == null
                ? '...'
                : '${AppFormat.litres(fuel.fold<double>(0, (s, f) => s + f.litres))}'
                      ' · ${AppFormat.lkr(fuel.fold<double>(0, (s, f) => s + f.totalCost))}',
          ),
          Container(
            width: 1,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: AppColors.border,
          ),
          half(
            'Expenses',
            expenses == null
                ? '...'
                : AppFormat.lkr(
                    expenses.fold<double>(0, (s, e) => s + e.amount),
                  ),
            badge: pending != null && pending > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inProgressBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$pending pending',
                      style: text.labelSmall?.copyWith(
                        color: AppColors.inProgress,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : null,
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
