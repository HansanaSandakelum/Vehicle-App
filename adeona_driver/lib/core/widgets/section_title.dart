import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Small grey heading above a group of content, e.g. "VEHICLE".
/// [trailing] (optional) is shown on the right, e.g. a total "LKR 600.00".
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.textSecondary,
      letterSpacing: 0.8,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4, right: 4),
      child: Row(
        children: [
          Expanded(child: Text(title.toUpperCase(), style: style)),
          if (trailing != null)
            Text(
              trailing!,
              style: style?.copyWith(
                color: AppColors.primary,
                letterSpacing: 0,
              ),
            ),
        ],
      ),
    );
  }
}
