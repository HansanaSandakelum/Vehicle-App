import 'package:material_ui/material_ui.dart';

import '../../../../core/location/geo_point.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../location_guard.dart';

enum _Status { loading, captured, needsPermission, failed }

/// Captures the current GPS position by itself as soon as it appears, and
/// reports it through [onChanged] (null = not available). Shows:
///   ⏳ Getting your location...
///   📍 Location captured · 6.92710, 79.86120 (±8 m)
///   ⚠ Location is off · [Allow]       ⚠ No GPS signal · [Retry]
class LocationCaptureTile extends StatefulWidget {
  const LocationCaptureTile({
    super.key,
    required this.onChanged,
    this.enabled = true,
  });

  final ValueChanged<GeoPoint?> onChanged;
  final bool enabled;

  @override
  State<LocationCaptureTile> createState() => _LocationCaptureTileState();
}

class _LocationCaptureTileState extends State<LocationCaptureTile> {
  _Status _status = _Status.loading;
  GeoPoint? _point;

  @override
  void initState() {
    super.initState();
    _capture();
  }

  Future<void> _capture() async {
    setState(() => _status = _Status.loading);
    GeoPoint? point;
    _Status status;
    if (await LocationService.check() != null) {
      status = _Status.needsPermission;
    } else {
      try {
        point = GeoPoint.fromPosition(await LocationService.current());
        status = _Status.captured;
      } catch (_) {
        status = _Status.failed;
      }
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      _point = point;
    });
    widget.onChanged(point);
  }

  Future<void> _allow() async {
    if (await ensureLocationReady(context) && mounted) _capture();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accuracy = _point?.accuracyMeters;

    final (
      Widget leading,
      String title,
      String? subtitle,
      Color bg,
    ) = switch (_status) {
      _Status.loading => (
        const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
        'Getting your location...',
        null,
        AppColors.inputFill,
      ),
      _Status.captured => (
        const Icon(Icons.location_on_rounded, color: AppColors.success),
        'Location captured',
        '${_point!.short}${accuracy == null ? '' : ' (±${accuracy.round()} m)'}',
        AppColors.successSoft,
      ),
      _Status.needsPermission => (
        const Icon(Icons.location_off_rounded, color: AppColors.warning),
        'Location is off',
        'Allow location to record where this happened.',
        AppColors.warningSoft,
      ),
      _Status.failed => (
        const Icon(Icons.gps_not_fixed_rounded, color: AppColors.warning),
        'No GPS signal',
        'Move to an open area and retry, or continue without it.',
        AppColors.warningSoft,
      ),
    };

    final Widget? action = switch (_status) {
      _Status.needsPermission => TextButton(
        onPressed: widget.enabled ? _allow : null,
        child: const Text('Allow'),
      ),
      _Status.failed || _Status.captured => IconButton(
        tooltip: 'Get location again',
        onPressed: widget.enabled ? _capture : null,
        icon: const Icon(Icons.refresh_rounded),
      ),
      _Status.loading => null,
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: text.titleSmall),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
