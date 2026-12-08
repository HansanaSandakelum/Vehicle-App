import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The label shown ABOVE a form field. [isRequired] adds a red *.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, this.isRequired = false});

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.error),
            ),
        ],
      ),
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: AppColors.textPrimary),
    );
  }
}
