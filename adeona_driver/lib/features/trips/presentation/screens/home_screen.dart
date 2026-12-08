import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/trips_provider.dart';
import '../widgets/home_header.dart';
import '../widgets/trip_card_skeleton.dart';
import '../widgets/trips_tabs_view.dart';

/// Trips tab: header, live trip card, Upcoming / History lists.
/// (GPS auto-sync and the bottom bar live in MainShell.)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driver = ref.watch(authProvider).driver;
    final tripsAsync = ref.watch(tripsProvider);

    return Scaffold(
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
              child: tripsAsync.when(
                loading: () => const TripListSkeleton(),
                error: (error, _) => ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(tripsProvider),
                ),
                data: (trips) => TripsTabsView(trips: trips),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
