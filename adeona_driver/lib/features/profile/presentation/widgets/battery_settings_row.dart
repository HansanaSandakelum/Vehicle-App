import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/info_row.dart';
import '../../../gps/presentation/battery_prompt.dart';

/// Profile row: "Battery: Unrestricted" or "Battery: Optimised · Fix".
/// Re-checks when the driver comes back from the settings screen.
class BatterySettingsRow extends StatefulWidget {
  const BatterySettingsRow({super.key});

  @override
  State<BatterySettingsRow> createState() => _BatterySettingsRowState();
}

class _BatterySettingsRowState extends State<BatterySettingsRow>
    with WidgetsBindingObserver {
  bool? _unrestricted; // null = still checking

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // to know when the app resumes
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await BatteryOptimization.isUnrestricted();
    if (mounted) setState(() => _unrestricted = ok);
  }

  @override
  Widget build(BuildContext context) {
    final ok = _unrestricted;
    return InfoRow(
      icon: Icons.battery_charging_full_rounded,
      label: 'Background battery use',
      value: ok == null
          ? 'Checking...'
          : ok
          ? 'Unrestricted (recommended)'
          : 'Optimised: tracking may pause',
      trailing: ok == false
          ? TextButton(
              onPressed: BatteryOptimization.openSettings,
              child: const Text('Fix'),
            )
          : null,
    );
  }
}
