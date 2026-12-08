import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Pickup → (waypoints) → Destination, drawn as stops joined by a line.
///
/// [dense] = compact version for list cards: one line per stop, and the
/// waypoints squeezed into a single "via ..." line so cards stay short.
class RouteTimeline extends StatelessWidget {
  const RouteTimeline({
    super.key,
    required this.pickup,
    required this.destination,
    this.waypoints = const [],
    this.dense = false,
  });

  final String pickup;
  final String destination;

  /// Planned stops between pickup and destination, in order.
  final List<String> waypoints;
  final bool dense;

  /// "via Pinnawala" / "via Pinnawala + 2 more stops"
  String get _viaText {
    final more = waypoints.length - 1;
    if (more <= 0) return 'via ${waypoints.first}';
    return 'via ${waypoints.first} + $more more ${more == 1 ? 'stop' : 'stops'}';
  }

  @override
  Widget build(BuildContext context) {
    final line = _Connector(height: dense ? 10 : 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Stop(
          icon: Icons.radio_button_checked_rounded,
          color: AppColors.primary,
          label: 'Pickup',
          value: pickup,
          dense: dense,
        ),
        line,
        if (waypoints.isNotEmpty) ...[
          if (dense)
            _Stop(
              icon: Icons.more_vert_rounded,
              color: AppColors.textSecondary,
              label: '',
              value: _viaText,
              dense: true,
              muted: true,
            )
          else
            for (final (i, place) in waypoints.indexed) ...[
              _Stop(
                icon: Icons.adjust_rounded,
                color: AppColors.textSecondary,
                label: 'Stop ${i + 1}',
                value: place,
                dense: false,
              ),
              line,
            ],
          if (dense) line,
        ],
        _Stop(
          icon: Icons.location_on_rounded,
          color: AppColors.inProgress,
          label: 'Destination',
          value: destination,
          dense: dense,
        ),
      ],
    );
  }
}

/// The vertical line between two stops, centred under the 22px icon.
class _Connector extends StatelessWidget {
  const _Connector({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Container(width: 2, height: height, color: AppColors.border),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.dense,
    this.muted = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final bool dense;

  /// Grey, smaller text (the "via ..." line on cards).
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final valueStyle = muted
        ? text.bodySmall?.copyWith(color: AppColors.textSecondary)
        : (dense ? text.bodyMedium : text.bodyLarge)?.copyWith(
            fontWeight: FontWeight.w500,
          );
    return Row(
      crossAxisAlignment: dense
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: dense
              ? Text(
                  value,
                  style: valueStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(value, style: valueStyle),
                  ],
                ),
        ),
      ],
    );
  }
}
