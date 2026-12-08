import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// One item in a [TripInfoStrip].
class TripInfoItem {
  const TripInfoItem(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;
}

/// Tinted strip at the top of trip forms (Fuel, Expense, ...), e.g.
///   Trip TRIP-000012 | Vehicle CAB-4521 | Tank 70 L
class TripInfoStrip extends StatelessWidget {
  const TripInfoStrip({super.key, required this.items});

  final List<TripInfoItem> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Column(
                children: [
                  Icon(item.icon, size: 20, color: AppColors.primary),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  // Long values (e.g. a company name) end with "…" instead
                  // of shrinking to unreadable text.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      item.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: text.labelLarge?.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
