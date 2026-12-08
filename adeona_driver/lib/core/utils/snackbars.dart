import 'package:material_ui/material_ui.dart';

/// A global key attached to MaterialApp, so we can show a snackbar from
/// ANYWHERE (even from non-widget code like the 401 logout) without context.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Modern dark floating snackbar with a coloured icon.
/// Usage: `AppSnackbar.success('Fuel record saved');`
class AppSnackbar {
  AppSnackbar._();

  // Light tints read well on the dark snackbar background.
  static const Color _green = Color(0xFF4ADE80);
  static const Color _red = Color(0xFFF87171);
  static const Color _blue = Color(0xFF93C5FD);

  static void success(String message) =>
      _show(message, _green, Icons.check_circle_rounded);

  static void error(String message) =>
      _show(message, _red, Icons.error_rounded);

  static void info(String message) => _show(message, _blue, Icons.info_rounded);

  static void _show(String message, Color iconColor, IconData icon) {
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar() // Don't stack many snackbars.
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}
