import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../auth/data/models/driver.dart';
import 'refresh_trips_button.dart';

/// "Good morning, / Kasun" + refresh button + avatar (tap → Profile).
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.driver});

  final Driver? driver;

  String _greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning,';
    if (now.hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(DateTime.now()),
                style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(driver?.firstName ?? 'Driver', style: text.headlineSmall),
            ],
          ),
        ),
        const RefreshTripsButton(),
        const SizedBox(width: 10),
        // Semantics + InkWell: accessible, big round tap target.
        Semantics(
          button: true,
          label: 'Open profile',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.push(AppRoutes.profile),
            child: InitialsAvatar(initials: driver?.initials ?? 'D', size: 48),
          ),
        ),
      ],
    );
  }
}
