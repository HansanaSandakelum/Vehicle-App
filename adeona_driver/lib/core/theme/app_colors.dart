import 'package:material_ui/material_ui.dart';

/// Brand colours + a modern neutral (slate) palette.
/// Change [primary] here if you get the exact brand hex code.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF0F7B6C); // Adeona teal/green
  static const Color primaryDark = Color(0xFF0A5E53);
  static const Color primarySoft = Color(0xFFE8F5F2); // tinted backgrounds

  /// Used on the splash screen, logo and live-trip banner.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14937F), primaryDark],
  );

  // Surfaces
  static const Color background = Color(0xFFF6F8FA); // page background
  static const Color surface = Colors.white; // cards, sheets
  static const Color inputFill = Color(0xFFF1F4F7); // text fields
  static const Color border = Color(0xFFE7EBF0);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Feedback (strong colour + soft background)
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFECFDF3);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFFF7E6);

  // Trip status chips
  static const Color assigned = Color(0xFF2563EB); // blue
  static const Color assignedBg = Color(0xFFEFF4FF);
  static const Color inProgress = Color(0xFFB45309); // amber
  static const Color inProgressBg = Color(0xFFFFF4DB);
  static const Color completed = Color(0xFF15803D); // green
  static const Color completedBg = Color(0xFFE7F8EE);

  /// Very soft shadow for cards ("floating" look without heavy borders).
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 18, offset: Offset(0, 6)),
  ];
}
