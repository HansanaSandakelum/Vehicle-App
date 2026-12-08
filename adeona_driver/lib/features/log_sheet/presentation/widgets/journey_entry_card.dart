import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/journey_entry.dart';

/// One journey:  [18/11/2026]                 [82 km]
///               BIA Katunayake → Kadawatha
///               125,430  →  125,512             🗑
class JourneyEntryCard extends StatelessWidget {
  const JourneyEntryCard({
    super.key,
    required this.entry,
    this.onDelete,
    this.isDeleting = false,
  });

  final JourneyEntry entry;
  final VoidCallback? onDelete; // null = no delete button (read-only)
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(AppFormat.date(entry.date), style: muted),
              const Spacer(),
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppFormat.km(entry.totalKm),
                  style: text.labelMedium?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(entry.details, style: text.titleSmall),
          ),
          Row(
            children: [
              Text('Start ', style: muted),
              Text(AppFormat.meter(entry.startMeter), style: text.bodyMedium),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
              Text('End ', style: muted),
              Text(AppFormat.meter(entry.endMeter), style: text.bodyMedium),
              const Spacer(),
              if (onDelete != null)
                isDeleting
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: 'Delete entry',
                        onPressed: onDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                        ),
                      )
              else
                const SizedBox(height: 40),
            ],
          ),
        ],
      ),
    );
  }
}
