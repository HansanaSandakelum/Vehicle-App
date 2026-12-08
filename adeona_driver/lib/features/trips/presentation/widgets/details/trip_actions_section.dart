import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/snackbars.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../gps/presentation/gps_actions.dart';
import '../../../data/models/trip.dart';
import '../../../data/models/trip_action.dart';
import '../complete_trip_sheet.dart';
import '../start_trip_sheet.dart';

/// "Complete Trip" (big button) + a grid of action tiles.
/// Only actions allowed for the trip's status are shown.
class TripActionsSection extends ConsumerWidget {
  const TripActionsSection({super.key, required this.trip});

  final Trip trip;

  static IconData iconFor(TripAction action) {
    switch (action) {
      case TripAction.start:
        return Icons.play_arrow_rounded;
      case TripAction.complete:
        return Icons.flag_rounded;
      case TripAction.fuel:
        return Icons.local_gas_station_rounded;
      case TripAction.expense:
        return Icons.receipt_long_rounded;
      case TripAction.inspection:
        return Icons.fact_check_rounded;
      case TripAction.logSheet:
        return Icons.menu_book_rounded;
      case TripAction.gpsPing:
        return Icons.my_location_rounded;
    }
  }

  Future<void> _complete(BuildContext context) async {
    final done = await showCompleteTripSheet(context, trip);
    if (done) AppSnackbar.success('${trip.tripNumber} completed. Great job!');
  }

  Future<void> _start(BuildContext context) async {
    final started = await showStartTripSheet(context, trip);
    if (started) {
      AppSnackbar.success('${trip.tripNumber} started. Drive safely!');
    }
  }

  void _onAction(BuildContext context, WidgetRef ref, TripAction action) {
    switch (action) {
      case TripAction.start:
        _start(context);
      case TripAction.complete:
        _complete(context);
      case TripAction.fuel:
        context.push(AppRoutes.fuel(trip.id));
      case TripAction.expense:
        context.push(AppRoutes.expense(trip.id));
      case TripAction.inspection:
        context.push(AppRoutes.inspection(trip.id));
      case TripAction.logSheet:
        context.push(AppRoutes.logSheet(trip.id));
      case TripAction.gpsPing:
        sendGpsPing(context, ref, trip);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = TripAction.allowedFor(trip.status);
    // Start / Complete are big buttons; everything else is a tile.
    const bigActions = {TripAction.start, TripAction.complete};
    final tiles = TripAction.values
        .where((a) => !bigActions.contains(a) && allowed.contains(a))
        .toList();

    if (allowed.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Trip actions'),
        for (final big in bigActions)
          if (allowed.contains(big)) ...[
            FilledButton.icon(
              onPressed: () => _onAction(context, ref, big),
              icon: Icon(iconFor(big)),
              label: Text(big.label),
            ),
            const SizedBox(height: 12),
          ],
        // GridView inside a ListView: shrinkWrap + no own scrolling.
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          // Without this the grid adds the phone's bottom safe-area padding.
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            for (final action in tiles)
              _ActionTile(
                icon: iconFor(action),
                label: action.label,
                onTap: () => _onAction(context, ref, action),
              ),
          ],
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
