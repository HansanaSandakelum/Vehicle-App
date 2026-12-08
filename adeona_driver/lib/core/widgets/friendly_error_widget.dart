import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shown INSTEAD of Flutter's red/grey "error" box if a widget crashes while
/// drawing (release builds). The rest of the app keeps working; the driver
/// can go back or pull to refresh.
class FriendlyErrorWidget extends StatelessWidget {
  const FriendlyErrorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // No Theme/Directionality may exist here, so set them explicitly.
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.background,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sentiment_dissatisfied_rounded,
                  size: 40,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 12),
                Text(
                  'Something went wrong showing this part.\nPlease go back and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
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
