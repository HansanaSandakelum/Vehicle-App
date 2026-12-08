import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../trips/data/models/trip.dart';
import '../../data/models/log_sheet.dart';

/// 2×2 summary cards: Vehicle & Driver | Customer & Route
///                    Total distance   | Fuel & Expenses
class LogSheetSummaryGrid extends StatelessWidget {
  const LogSheetSummaryGrid({
    super.key,
    required this.sheet,
    required this.trip,
    required this.driverName,
  });

  final LogSheet sheet;
  final Trip trip;
  final String? driverName; // logged-in driver (fallback)

  /// "Bandaranaike Intl. Airport, Katunayake" → "Bandaranaike Intl. Airport"
  /// so both ends of the route fit in the small card.
  static String _short(String place) => place.split(',').first.trim();

  @override
  Widget build(BuildContext context) {
    final vehicle = sheet.vehicleNumber ?? trip.vehicle.number;
    final model = sheet.vehicleModel ?? trip.vehicle.model;
    final driver = sheet.driverName ?? driverName;
    final journeys = sheet.journeys.length;

    final cards = [
      _SummaryCard(
        icon: Icons.directions_car_rounded,
        label: 'Vehicle & driver',
        value: vehicle,
        sub: [model, driver].whereType<String>().join(' · '),
      ),
      _SummaryCard(
        icon: Icons.person_pin_circle_rounded,
        label: 'Customer & route',
        value: sheet.customerName ?? trip.clientName,
        sub: '${_short(trip.pickupLocation)} → ${_short(trip.destination)}',
      ),
      _SummaryCard(
        icon: Icons.route_rounded,
        label: 'Total distance',
        value: AppFormat.km(sheet.totalKm),
        sub: '$journeys ${journeys == 1 ? 'journey' : 'journeys'}',
        highlight: true,
      ),
      _SummaryCard(
        icon: Icons.account_balance_wallet_rounded,
        label: 'Fuel & expenses',
        value: AppFormat.lkr(sheet.totalFuelCost + sheet.totalExpenses),
        sub:
            'Fuel ${AppFormat.litres(sheet.totalFuelLitres)} · '
            'Exp. ${AppFormat.lkr(sheet.totalExpenses)}',
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.15,
      children: cards,
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      color: highlight ? AppColors.primarySoft : AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(
            label,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primaryDark : AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          Text(
            sub,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
