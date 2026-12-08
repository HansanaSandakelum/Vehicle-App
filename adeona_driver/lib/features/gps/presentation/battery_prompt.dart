import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Phone makers (Xiaomi, Oppo, Vivo, Huawei, Samsung...) often pause apps in
/// the background to save battery, which would stop 5-minute GPS sharing.
/// Being on Android's "unrestricted battery" list fixes that.
///
/// We open the system settings list (no special permission needed) instead
/// of the one-tap REQUEST_IGNORE_BATTERY_OPTIMIZATIONS popup, which Google
/// Play only allows for a few app types.
class BatteryOptimization {
  BatteryOptimization._();

  static const _askedKey = 'battery_prompt_shown';

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  /// true = the app may run freely in the background.
  static Future<bool> isUnrestricted() async =>
      !_isAndroid || await FlutterForegroundTask.isIgnoringBatteryOptimizations;

  static Future<void> openSettings() =>
      FlutterForegroundTask.openIgnoreBatteryOptimizationSettings();

  /// Shows the explanation ONCE (first time tracking starts), if needed.
  static Future<void> promptOnce(BuildContext context) async {
    if (await isUnrestricted()) return;
    if (await FlutterForegroundTask.getData<bool>(key: _askedKey) == true) {
      return;
    }
    await FlutterForegroundTask.saveData(key: _askedKey, value: true);
    if (!context.mounted) return;
    final open = await showDialog<bool>(
      context: context,
      builder: (_) => const _BatteryDialog(),
    );
    if (open == true) await openSettings();
  }
}

class _BatteryDialog extends StatelessWidget {
  const _BatteryDialog();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.battery_saver_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text('Keep location sharing reliable', style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Some phones pause apps to save battery, which can stop live trip '
              'tracking. On the next screen, find Adeona Driver and choose '
              '"Allow" / "Unrestricted" / "Don\'t optimise".',
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Not now'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Fix now'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
