import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/battery_settings_row.dart';
import '../widgets/profile_header_card.dart';

/// Simple profile: driver details + logout.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to see your trips.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _isLoggingOut = true);
    await ref.read(authProvider.notifier).logout();
    // The router now shows Login automatically; this screen is closed.
    if (mounted) setState(() => _isLoggingOut = false);
  }

  @override
  Widget build(BuildContext context) {
    final driver = ref.watch(authProvider).driver;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.pagePadding),
        children: [
          ProfileHeaderCard(driver: driver),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: driver?.email,
                ),
                const Divider(),
                InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: driver?.phone,
                ),
                const Divider(),
                InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'License No.',
                  value: driver?.licenseNo,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const AppCard(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                BatterySettingsRow(),
                Divider(),
                InfoRow(
                  icon: Icons.cloud_outlined,
                  label: 'Data source',
                  value: AppConfig.useMockData
                      ? 'Demo (sample data)'
                      : 'Live server',
                ),
                Divider(),
                InfoRow(
                  icon: Icons.info_outline_rounded,
                  label: 'App version',
                  value: AppConfig.appVersion,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
            ),
            onPressed: _isLoggingOut ? null : _logout,
            icon: _isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
            label: Text(_isLoggingOut ? 'Logging out...' : 'Log out'),
          ),
        ],
      ),
    );
  }
}
