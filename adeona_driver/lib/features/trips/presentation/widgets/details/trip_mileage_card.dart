import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../data/models/trip.dart';

/// Three numbers side by side: Start mileage | End mileage | Km travelled.
class TripMileageCard extends StatelessWidget {
  const TripMileageCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Stat(
                label: 'Start mileage',
                value: AppFormat.km(trip.startMileage),
              ),
              const _VerticalDivider(),
              _Stat(label: 'End mileage', value: AppFormat.km(trip.endMileage)),
              const _VerticalDivider(),
              _Stat(
                label: 'Km travelled',
                value: AppFormat.km(trip.kmTravelled),
                highlight: true,
              ),
            ],
          ),
          if (trip.endMileage == null) ...[
            const SizedBox(height: 12),
            Text(
              'End mileage is recorded when you complete the trip.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          // FittedBox: big odometer numbers shrink instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: text.titleMedium?.copyWith(
                color: highlight ? AppColors.primary : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 36, color: AppColors.border);
}
