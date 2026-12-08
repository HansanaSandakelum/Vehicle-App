import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The app's logo mark: a rounded square with a car icon.
/// [inverted] = white tile with teal icon (for use on teal backgrounds).
/// Phase 10 can swap the icon for the real Adeona logo image.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 64, this.inverted = false});

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : null,
        gradient: inverted ? null : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.primary).withValues(
              alpha: inverted ? 0.12 : 0.28,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(
        Icons.directions_car_filled_rounded,
        size: size * 0.52,
        color: inverted ? AppColors.primary : Colors.white,
      ),
    );
  }
}
