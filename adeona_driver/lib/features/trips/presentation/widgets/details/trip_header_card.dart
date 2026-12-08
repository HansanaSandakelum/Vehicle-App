import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/phone_launcher.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../data/models/trip.dart';

/// Client name/phone with a round "Call client" button.
/// (Trip number and status are in the app bar.)
class TripHeaderCard extends StatelessWidget {
  const TripHeaderCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final phone = trip.clientPhone;
    final hasPhone = phone != null && phone.isNotEmpty;

    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Client',
                  style: text.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(trip.clientName, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  hasPhone ? phone : 'No phone number',
                  style: text.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (hasPhone) ...[
            const SizedBox(width: 12),
            IconButton.filled(
              tooltip: 'Call client',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                fixedSize: const Size(52, 52),
              ),
              onPressed: () => PhoneLauncher.call(phone),
              icon: const Icon(Icons.call_rounded),
            ),
          ],
        ],
      ),
    );
  }
}
