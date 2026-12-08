import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../providers/trips_provider.dart';

/// Round refresh icon in the Home header. Shows a spinner while loading
/// and can't be tapped twice.
class RefreshTripsButton extends ConsumerStatefulWidget {
  const RefreshTripsButton({super.key});

  @override
  ConsumerState<RefreshTripsButton> createState() => _RefreshTripsButtonState();
}

class _RefreshTripsButtonState extends ConsumerState<RefreshTripsButton> {
  bool _busy = false;

  Future<void> _refresh() async {
    setState(() => _busy = true);
    await Future.wait([
      ref.read(tripsProvider.notifier).refresh(),
      ref.read(notificationsProvider.notifier).refresh(),
    ]);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Refresh trips',
      onPressed: _busy ? null : _refresh,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.border),
        fixedSize: const Size(48, 48),
      ),
      icon: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          : const Icon(Icons.refresh_rounded, color: AppColors.textPrimary),
    );
  }
}
