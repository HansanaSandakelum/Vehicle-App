import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../trips/data/models/trip.dart';
import '../../../trips/presentation/providers/trips_provider.dart';
import '../battery_prompt.dart';
import '../providers/gps_tracking_provider.dart';

/// Invisible helper placed on the Home screen. Whenever the trips list
/// loads or changes, it starts tracking for the In Progress trip, or stops
/// tracking if there is none (e.g. after the trip is completed).
class GpsAutoSync extends ConsumerStatefulWidget {
  const GpsAutoSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<GpsAutoSync> createState() => _GpsAutoSyncState();
}

class _GpsAutoSyncState extends ConsumerState<GpsAutoSync> {
  @override
  void initState() {
    super.initState();
    // listenManual + fireImmediately: also react to the CURRENT value,
    // not only to future changes.
    ref.listenManual(tripsProvider, (_, next) {
      // While reloading, Riverpod still shows the OLD list. Acting on it
      // could restart tracking right after logout, so wait for fresh data.
      if (next.isLoading) return;
      if (ref.read(authProvider).status != AuthStatus.authenticated) return;
      final trips = next.value;
      if (trips == null) return; // error: change nothing
      ref.read(gpsTrackingProvider.notifier).syncWithLiveTrip(trips.liveTrip);
    }, fireImmediately: true);

    // The first time tracking switches ON, explain battery optimisation once.
    ref.listenManual(gpsTrackingProvider.select((s) => s.isActive), (
      was,
      isActive,
    ) {
      if (isActive && was != true && mounted) {
        BatteryOptimization.promptOnce(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
