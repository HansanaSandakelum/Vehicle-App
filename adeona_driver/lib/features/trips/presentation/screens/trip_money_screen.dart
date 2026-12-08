import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../expenses/data/models/expense_entry.dart';
import '../../../expenses/data/repository/expense_repository.dart';
import '../../../expenses/presentation/widgets/expense_status_chip.dart';
import '../../../fuel/data/models/fuel_entry.dart';
import '../../../fuel/data/repository/fuel_repository.dart';
import '../../data/models/trip_status.dart';
import '../providers/trips_provider.dart';

/// Fuel & expenses of one trip, with the office's review of each expense
/// (GET /driver/trips/{id}/fuel and /expenses).
class TripMoneyScreen extends ConsumerWidget {
  const TripMoneyScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripByIdProvider(tripId));
    final fuel = ref.watch(tripFuelProvider(tripId));
    final expenses = ref.watch(tripExpensesProvider(tripId));
    final canAdd = trip?.status == TripStatus.inProgress;

    Future<void> reload() async {
      ref.invalidate(tripFuelProvider(tripId));
      ref.invalidate(tripExpensesProvider(tripId));
      await Future.wait([
        ref
            .read(tripFuelProvider(tripId).future)
            .catchError((_) => <FuelEntry>[]),
        ref
            .read(tripExpensesProvider(tripId).future)
            .catchError((_) => <ExpenseEntry>[]),
      ]);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Fuel & expenses'),
            if (trip != null)
              Text(
                trip.tripNumber,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
      bottomNavigationBar: canAdd
          ? _BottomActions(
              onFuel: () => context.push(AppRoutes.fuel(tripId)),
              onExpense: () => context.push(AppRoutes.expense(tripId)),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppDimens.pagePadding,
            8,
            AppDimens.pagePadding,
            32,
          ),
          children: [
            _SummaryRow(fuel: fuel.value, expenses: expenses.value),
            const SizedBox(height: 24),
            SectionTitle(
              'Fuel',
              trailing: fuel.hasValue
                  ? AppFormat.litres(
                      fuel.value!.fold<double>(0, (s, f) => s + f.litres),
                    )
                  : null,
            ),
            _AsyncSection<FuelEntry>(
              value: fuel,
              empty: 'No fuel recorded for this trip.',
              onRetry: () => ref.invalidate(tripFuelProvider(tripId)),
              itemBuilder: (f) => _FuelRow(f),
            ),
            const SizedBox(height: 24),
            const SectionTitle('Expenses'),
            _AsyncSection<ExpenseEntry>(
              value: expenses,
              empty: 'No expenses recorded for this trip.',
              onRetry: () => ref.invalidate(tripExpensesProvider(tripId)),
              itemBuilder: (e) => _ExpenseRow(e),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.fuel, required this.expenses});

  final List<FuelEntry>? fuel;
  final List<ExpenseEntry>? expenses;

  @override
  Widget build(BuildContext context) {
    final fuelCost = fuel?.fold<double>(0, (s, f) => s + f.totalCost);
    final litres = fuel?.fold<double>(0, (s, f) => s + f.litres);
    final claimed = expenses?.fold<double>(0, (s, e) => s + e.amount);
    final payable = expenses?.fold<double>(0, (s, e) => s + e.payableAmount);
    final pending = expenses
        ?.where((e) => e.status == ExpenseStatus.pending)
        .length;

    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            label: 'Fuel',
            value: AppFormat.lkr(fuelCost),
            detail: fuel == null
                ? ' '
                : '${AppFormat.litres(litres)} · ${fuel!.length} '
                      '${fuel!.length == 1 ? 'fill' : 'fills'}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            label: 'Expenses claimed',
            value: AppFormat.lkr(claimed),
            detail: expenses == null
                ? ' '
                : pending! > 0
                ? '${AppFormat.lkr(payable)} approved · $pending pending'
                : '${AppFormat.lkr(payable)} approved',
            detailColor: AppColors.completed,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.detail,
    this.detailColor = AppColors.textSecondary,
  });

  final String label;
  final String value;
  final String detail;
  final Color detailColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            style: text.bodySmall?.copyWith(
              color: detailColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading spinner / retry / empty message / card with rows.
class _AsyncSection<T> extends StatelessWidget {
  const _AsyncSection({
    required this.value,
    required this.empty,
    required this.onRetry,
    required this.itemBuilder,
  });

  final AsyncValue<List<T>> value;
  final String empty;
  final VoidCallback onRetry;
  final Widget Function(T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final items = value.value;
    if (items == null) {
      if (value.hasError) {
        return AppCard(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Could not load. Retry'),
          ),
        );
      }
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          empty,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const Divider(),
            itemBuilder(item),
          ],
        ],
      ),
    );
  }
}

class _FuelRow extends StatelessWidget {
  const _FuelRow(this.f);

  final FuelEntry f;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final details = [
      f.fillType.label,
      if (f.createdAt != null) AppFormat.dateTime(f.createdAt),
      if (f.slipPhotoUrl != null) 'slip attached',
    ].join(' · ');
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
            child: const Icon(
              Icons.local_gas_station_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.stationName ?? f.fillType.label,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  details,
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
              Text(AppFormat.lkr(f.totalCost), style: text.labelLarge),
              Text(
                AppFormat.litres(f.litres),
                style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow(this.e);

  final ExpenseEntry e;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final adjusted =
        e.status == ExpenseStatus.adjusted &&
        e.approvedAmount != null &&
        e.approvedAmount != e.amount;
    final subtitle = [
      ?(e.description ?? e.place),
      if (e.receiptUrls.isNotEmpty)
        '${e.receiptUrls.length} '
            '${e.receiptUrls.length == 1 ? 'receipt' : 'receipts'}',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.categoryLabel, style: text.titleSmall),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (adjusted) ...[
                    Text(
                      AppFormat.lkr(e.amount),
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Text(
                      AppFormat.lkr(e.approvedAmount),
                      style: text.labelLarge,
                    ),
                  ] else
                    Text(AppFormat.lkr(e.amount), style: text.labelLarge),
                  const SizedBox(height: 6),
                  ExpenseStatusChip(e.status),
                ],
              ),
            ],
          ),
          if (e.reviewerComment != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Office: ${e.reviewerComment}',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.onFuel, required this.onExpense});

  final VoidCallback onFuel;
  final VoidCallback onExpense;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                  onPressed: onFuel,
                  icon: const Icon(Icons.local_gas_station_rounded),
                  label: const Text('Add fuel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onExpense,
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: const Text('Add expense'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
