import 'package:url_launcher/url_launcher.dart';

import 'snackbars.dart';

/// Opens the phone dialer with [number] filled in (the driver presses call).
class PhoneLauncher {
  PhoneLauncher._();

  static Future<void> call(String? number) async {
    // Keep digits and a leading +, e.g. "+94 77 123 4567" → "+94771234567"
    final cleaned = (number ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) {
      AppSnackbar.error('No phone number for this client.');
      return;
    }
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      // externalApplication: open the dialer as its OWN app. Otherwise
      // Android may keep the dialer inside our app's task, and tapping the
      // Adeona Driver icon later shows the old dialer instead of the app.
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) AppSnackbar.error('Could not open the phone app.');
    } catch (_) {
      AppSnackbar.error('Could not open the phone app.');
    }
  }
}
