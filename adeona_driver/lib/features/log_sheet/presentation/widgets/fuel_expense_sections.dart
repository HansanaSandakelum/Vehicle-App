import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../expenses/data/models/expense_entry.dart';
import '../../../fuel/data/models/fuel_entry.dart';

/// "Fuel entries": station, litres, rate, amount.
class FuelEntriesSection extends StatelessWidget {
  const FuelEntriesSection({
    super.key,
    required this.entries,
    required this.total,
  });

  final List<FuelEntry> entries;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Fuel entries', trailing: AppFormat.lkr(total)),
        if (entries.isEmpty)
          const _NoRows('No fuel recorded for this trip.')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (i, f) in entries.indexed) ...[
                  if (i > 0) const Divider(),
                  _Row(
                    icon: Icons.local_gas_station_rounded,
                    title: f.stationName ?? f.fillType.label,
                    subtitle:
                        '${AppFormat.date(f.createdAt)} · ${AppFormat.litres(f.litres)}'
                        ' @ ${AppFormat.lkr(f.ratePerLitre)}/L',
                    amount: AppFormat.lkr(f.totalCost),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// "Parking & incidental expenses": place, description, amount, status.
class ExpenseEntriesSection extends StatelessWidget {
  const ExpenseEntriesSection({
    super.key,
    required this.entries,
    required this.total,
  });

  final List<ExpenseEntry> entries;
  final double total;

  static StatusChip _chip(ExpenseStatus s) => switch (s) {
    ExpenseStatus.approved => StatusChip(
      label: s.label,
      color: AppColors.completed,
      background: AppColors.completedBg,
    ),
    ExpenseStatus.rejected => StatusChip(
      label: s.label,
      color: AppColors.error,
      background: AppColors.errorSoft,
    ),
    ExpenseStatus.pending => StatusChip(
      label: s.label,
      color: AppColors.inProgress,
      background: AppColors.inProgressBg,
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Parking & incidental expenses',
          trailing: AppFormat.lkr(total),
        ),
        if (entries.isEmpty)
          const _NoRows('No expenses recorded for this trip.')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (i, e) in entries.indexed) ...[
                  if (i > 0) const Divider(),
                  _Row(
                    icon: Icons.receipt_long_rounded,
                    title: e.place ?? e.categoryLabel,
                    subtitle: e.description ?? e.categoryLabel,
                    amount: AppFormat.lkr(e.amount),
                    badge: _chip(e.status),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: text.labelLarge),
              if (badge != null) ...[const SizedBox(height: 6), badge!],
            ],
          ),
        ],
      ),
    );
  }
}

class _NoRows extends StatelessWidget {
  const _NoRows(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}
