import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/inspection_checkpoint.dart';

/// One checkpoint tile. Tap: Not checked → PASS → FAIL → PASS → ...
/// [state]: true = PASS, false = FAIL, null = not checked yet.
class CheckpointTile extends StatelessWidget {
  const CheckpointTile({
    super.key,
    required this.checkpoint,
    required this.state,
    required this.onTap,
    this.highlightMissing = false,
  });

  final InspectionCheckpoint checkpoint;
  final bool? state;
  final VoidCallback? onTap; // null = read-only
  final bool highlightMissing; // amber border after a save attempt

  static IconData iconFor(InspectionCheckpoint c) => switch (c) {
    InspectionCheckpoint.oilLevel => Icons.oil_barrel_outlined,
    InspectionCheckpoint.fuelLevel => Icons.local_gas_station_outlined,
    InspectionCheckpoint.waterLevel => Icons.water_drop_outlined,
    InspectionCheckpoint.batteryCondition =>
      Icons.battery_charging_full_rounded,
    InspectionCheckpoint.bodyExterior => Icons.directions_car_outlined,
    InspectionCheckpoint.lightsIndicators => Icons.highlight_outlined,
    InspectionCheckpoint.tyreCondition => Icons.tire_repair_outlined,
    InspectionCheckpoint.spareWheel => Icons.album_outlined,
    InspectionCheckpoint.radioAudio => Icons.radio_outlined,
    InspectionCheckpoint.interiorGlass => Icons.window_outlined,
    InspectionCheckpoint.paSystem => Icons.campaign_outlined,
    InspectionCheckpoint.wheelBrush => Icons.cleaning_services_outlined,
    InspectionCheckpoint.wheelNuts => Icons.hardware_outlined,
    InspectionCheckpoint.jackHandle => Icons.handyman_outlined,
    InspectionCheckpoint.fireExtinguisher => Icons.fire_extinguisher_outlined,
    InspectionCheckpoint.passengerUmbrellas => Icons.beach_access_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (
      Color fg,
      Color bg,
      Color border,
      String pill,
      IconData mark,
    ) = switch (state) {
      true => (
        AppColors.success,
        AppColors.successSoft,
        AppColors.success.withValues(alpha: 0.45),
        'PASS',
        Icons.check_circle_rounded,
      ),
      false => (
        AppColors.error,
        AppColors.errorSoft,
        AppColors.error.withValues(alpha: 0.55),
        'FAIL',
        Icons.cancel_rounded,
      ),
      null => (
        AppColors.textMuted,
        AppColors.surface,
        highlightMissing ? AppColors.warning : AppColors.border,
        'NOT CHECKED',
        Icons.radio_button_unchecked_rounded,
      ),
    };

    // Semantics: screen readers say e.g. "Oil Level, PASS".
    return Semantics(
      button: onTap != null,
      label: '${checkpoint.label}, ${state == null ? 'not checked' : pill}',
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: border,
            width: highlightMissing && state == null ? 2 : 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      iconFor(checkpoint),
                      size: 24,
                      color: state == null ? AppColors.textSecondary : fg,
                    ),
                    const Spacer(),
                    Icon(mark, size: 22, color: fg),
                  ],
                ),
                const Spacer(),
                Text(
                  checkpoint.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  pill,
                  style: text.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
