import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../gps/presentation/widgets/gps_auto_sync.dart';
import '../providers/trips_provider.dart';
import '../widgets/home_header.dart';
import '../widgets/trip_card_skeleton.dart';
import '../widgets/trips_tabs_view.dart';

/// "Driver Portal" home: header, live banner, tabs, trip lists.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch = rebuild this screen when these values change.
    final driver = ref.watch(authProvider).driver;
    final tripsAsync = ref.watch(tripsProvider);

    // GpsAutoSync: starts/stops 5-minute tracking to match the live trip.
    return GpsAutoSync(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.pagePadding,
                  12,
                  AppDimens.pagePadding,
                  0,
                ),
                child: HomeHeader(driver: driver),
              ),
              Expanded(
                // .when() picks what to show for each state of the request.
                child: tripsAsync.when(
                  loading: () => const TripListSkeleton(),
                  error: (error, _) => ErrorView(
                    error: error,
                    // invalidate = throw away the old result and load again
                    onRetry: () => ref.invalidate(tripsProvider),
                  ),
                  data: (trips) => TripsTabsView(trips: trips),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
