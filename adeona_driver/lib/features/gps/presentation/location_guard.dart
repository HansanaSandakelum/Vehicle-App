import 'package:material_ui/material_ui.dart';

import '../../../core/location/location_service.dart';
import '../../../core/theme/app_colors.dart';

/// Makes sure GPS is on and permission is granted, asking the driver and
/// explaining what to do if not. Returns true when location can be used.
Future<bool> ensureLocationReady(BuildContext context) async {
  final problem = await LocationService.ensurePermission();
  if (problem == null) return true;
  if (!context.mounted) return false;
  final tappedAction = await _showProblemDialog(context, problem);
  // "Try again" after a simple denial: ask again and, if allowed now,
  // carry on straight away (no need to tap the button a second time).
  if (tappedAction && problem == LocationProblem.denied && context.mounted) {
    return ensureLocationReady(context);
  }
  return false; // Settings opened: the driver taps again when back.
}

/// Returns true if the driver tapped the main action button.
Future<bool> _showProblemDialog(
  BuildContext context,
  LocationProblem problem,
) async {
  final (
    IconData icon,
    String title,
    String message,
    String action,
    Future<bool> Function()? onAction,
  ) = switch (problem) {
    LocationProblem.serviceOff => (
      Icons.location_off_rounded,
      'Turn on Location',
      'Your phone\'s GPS is switched off. Turn on Location so the office '
          'can see where your trip is.',
      'Turn on GPS',
      LocationService.openLocationSettings,
    ),
    LocationProblem.denied => (
      Icons.my_location_rounded,
      'Location permission needed',
      'Adeona Driver needs your location to share live trip progress with '
          'the office. When Android asks, choose "While using the app".',
      'Try again',
      null, // handled by ensureLocationReady (asks again)
    ),
    LocationProblem.deniedForever => (
      Icons.settings_rounded,
      'Allow location in Settings',
      'Location access is blocked for Adeona Driver. Open Settings → '
          'Permissions → Location and choose "Allow only while using the app".',
      'Open Settings',
      LocationService.openAppSettings,
    ),
  };

  final tapped = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final text = Theme.of(ctx).textTheme;
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.warningSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.warning, size: 28),
              ),
              const SizedBox(height: 16),
              Text(title, style: text.titleLarge),
              const SizedBox(height: 8),
              Text(
                message,
                style: text.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Not now'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(ctx).pop(true);
                        onAction?.call(); // open GPS / app settings
                      },
                      child: Text(action),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return tapped ?? false;
}
