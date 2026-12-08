import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/snackbars.dart';
import '../../../data/models/trip.dart';
import '../../../data/models/trip_action.dart';
import '../complete_trip_sheet.dart';
import '../start_trip_sheet.dart';

IconData _iconFor(TripAction action) => switch (action) {
  TripAction.start => Icons.play_arrow_rounded,
  TripAction.complete => Icons.flag_rounded,
  TripAction.fuel => Icons.local_gas_station_rounded,
  TripAction.expense => Icons.receipt_long_rounded,
  TripAction.inspection => Icons.fact_check_rounded,
  TripAction.logSheet => Icons.menu_book_rounded,
  TripAction.gpsPing => Icons.my_location_rounded,
};

/// Row of quick-action tiles (Fuel, Expense, Inspection, Log sheet).
/// Start / Complete live in [TripPrimaryActionBar] at the bottom, and
/// "send location now" is on the GPS card.
class TripActionsSection extends StatelessWidget {
  const TripActionsSection({super.key, required this.trip});

  final Trip trip;

  static const _tiles = [
    TripAction.fuel,
    TripAction.expense,
    TripAction.inspection,
    TripAction.logSheet,
  ];

  void _open(BuildContext context, TripAction action) {
    final route = switch (action) {
      TripAction.fuel => AppRoutes.fuel(trip.id),
      TripAction.expense => AppRoutes.expense(trip.id),
      TripAction.inspection => AppRoutes.inspection(trip.id),
      _ => AppRoutes.logSheet(trip.id),
    };
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final allowed = TripAction.allowedFor(trip.status);
    final tiles = _tiles.where(allowed.contains).toList();
    if (tiles.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (final (i, action) in tiles.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _ActionTile(
              icon: _iconFor(action),
              label: action.label,
              onTap: () => _open(context, action),
            ),
          ),
        ],
        // Keep tiles the same size when fewer than 4 are allowed.
        for (var i = tiles.length; i < _tiles.length; i++) ...[
          const SizedBox(width: 10),
          const Expanded(child: SizedBox.shrink()),
        ],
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
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 76,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Big Start / Complete button pinned to the bottom of Trip Details,
/// always within thumb reach. Shows nothing when neither is allowed.
class TripPrimaryActionBar extends StatelessWidget {
  const TripPrimaryActionBar({super.key, required this.trip});

  final Trip trip;

  Future<void> _start(BuildContext context) async {
    if (await showStartTripSheet(context, trip)) {
      AppSnackbar.success('${trip.tripNumber} started. Drive safely!');
    }
  }

  Future<void> _complete(BuildContext context) async {
    if (await showCompleteTripSheet(context, trip)) {
      AppSnackbar.success('${trip.tripNumber} completed. Great job!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed = TripAction.allowedFor(trip.status);
    final TripAction action;
    if (allowed.contains(TripAction.start)) {
      action = TripAction.start;
    } else if (allowed.contains(TripAction.complete)) {
      action = TripAction.complete;
    } else {
      return const SizedBox.shrink();
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.pagePadding,
            12,
            AppDimens.pagePadding,
            12,
          ),
          child: FilledButton.icon(
            onPressed: () => action == TripAction.start
                ? _start(context)
                : _complete(context),
            icon: Icon(_iconFor(action)),
            label: Text(action.label),
          ),
        ),
      ),
    );
  }
}
