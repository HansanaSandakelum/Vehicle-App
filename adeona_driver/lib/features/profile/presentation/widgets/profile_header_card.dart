import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/data/models/driver.dart';

/// Big avatar, driver name, employee number and a "Driver" role chip.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.driver});

  final Driver? driver;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          InitialsAvatar(initials: driver?.initials ?? 'D', size: 76),
          const SizedBox(height: 14),
          Text(driver?.name ?? 'Driver', style: text.titleLarge),
          if (driver?.employeeNo != null) ...[
            const SizedBox(height: 2),
            Text(
              driver!.employeeNo!,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 12),
          const StatusChip(
            label: 'Driver',
            color: AppColors.primary,
            background: AppColors.primarySoft,
          ),
        ],
      ),
    );
  }
}
