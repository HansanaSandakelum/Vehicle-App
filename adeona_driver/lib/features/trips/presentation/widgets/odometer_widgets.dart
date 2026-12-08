import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';

/// A trip longer than this is flagged "very long, please check" (typo?).
const double unusualTripKm = 1000;

/// Tinted row:  ▶ Start mileage            125,430 km
class OdometerInfoRow extends StatelessWidget {
  const OdometerInfoRow({
    super.key,
    required this.label,
    required this.km,
    this.icon = Icons.play_circle_outline_rounded,
  });

  final String label;
  final double? km;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(label, style: text.bodyMedium),
          const Spacer(),
          Text(
            AppFormat.km(km),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Live "Distance travelled: 115 km" under an end-odometer field.
class KmPreview extends StatelessWidget {
  const KmPreview({super.key, required this.controller, required this.start});

  final TextEditingController controller;
  final double? start;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final end = double.tryParse(controller.text);
        if (start == null || end == null || end < start!) {
          return const SizedBox.shrink();
        }
        final km = end - start!;
        final unusual = km > unusualTripKm;
        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: Text(
            'Distance travelled: ${AppFormat.km(km)}'
            '${unusual ? '  (very long, please check)' : ''}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: unusual ? AppColors.warning : AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}
