import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/phone_launcher.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../data/models/trip.dart';
import '../trip_status_chip.dart';

/// Trip number + status, client name/phone and the "Call Client" button.
class TripHeaderCard extends StatelessWidget {
  const TripHeaderCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasPhone = trip.clientPhone != null && trip.clientPhone!.isNotEmpty;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trip.tripNumber,
                  style: text.titleMedium?.copyWith(color: AppColors.primary),
                ),
              ),
              TripStatusChip(trip.status),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Client',
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(trip.clientName, style: text.titleLarge),
          if (hasPhone) ...[
            const SizedBox(height: 2),
            Text(
              trip.clientPhone!,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
              side: BorderSide.none,
            ),
            // Disabled (null) when there is no phone number.
            onPressed: hasPhone
                ? () => PhoneLauncher.call(trip.clientPhone)
                : null,
            icon: const Icon(Icons.call_rounded),
            label: Text(hasPhone ? 'Call ' : 'No phone number'),
          ),
        ],
      ),
    );
  }
}
