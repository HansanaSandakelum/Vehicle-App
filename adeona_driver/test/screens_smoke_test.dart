// Renders the redesigned screens with the built-in sample data, on a small
// phone, to catch layout overflows and crashes.
// Run with sample data on:  flutter test --dart-define=USE_MOCK=true
import 'package:adeona_driver/core/config/app_config.dart';
import 'package:adeona_driver/core/router/app_router.dart';
import 'package:adeona_driver/core/theme/app_theme.dart';
import 'package:adeona_driver/features/auth/data/repository/mock_auth_repository.dart';
import 'package:adeona_driver/features/auth/presentation/providers/auth_provider.dart';
import 'package:adeona_driver/features/gps/presentation/providers/gps_tracking_provider.dart';
import 'package:adeona_driver/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:adeona_driver/features/profile/presentation/screens/profile_screen.dart';
import 'package:adeona_driver/features/trips/presentation/screens/home_screen.dart';
import 'package:adeona_driver/features/trips/presentation/screens/trip_details_screen.dart';
import 'package:adeona_driver/features/trips/presentation/screens/trip_money_screen.dart';
import 'package:adeona_driver/features/trips/presentation/widgets/trip_list_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _LoggedIn extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    AuthStatus.authenticated,
    driver: MockAuthRepository.demoDriver,
  );
}

class _GpsOn extends GpsTrackingNotifier {
  @override
  GpsTrackingState build() => GpsTrackingState(
    isActive: true,
    tripId: '12',
    lastPingAt: DateTime.now().subtract(const Duration(minutes: 2)),
  );
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(360, 740); // small Android phone
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith(_LoggedIn.new),
        gpsTrackingProvider.overrideWith(_GpsOn.new),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: screen),
    ),
  );
  // Let the sample "network" delays finish.
  await tester.pump(AppConfig.mockDelay * 2);
  await tester.pump(AppConfig.mockDelay * 2);
}

/// pumpAndSettle never ends while the live dot pulses: pump a fixed time.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(AppConfig.mockDelay * 2);
}

void main() {
  final skip = AppConfig.useMockData
      ? null
      : 'needs --dart-define=USE_MOCK=true';

  testWidgets('Home', skip: skip != null, (tester) async {
    await _pump(tester, const HomeScreen());
    expect(find.text('LIVE TRIP'), findsOneWidget);
    expect(find.textContaining('Upcoming'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Next ·'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(TripListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.textContaining('Next ·'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Trip details (in progress)', skip: skip != null, (tester) async {
    await _pump(tester, const TripDetailsScreen(tripId: '12'));
    expect(find.text('Trip progress'), findsOneWidget);
    expect(find.byTooltip('Call client'), findsOneWidget);
    expect(find.text('Complete Trip'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Send now'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Send now'), findsOneWidget);
    // Bottom of the page renders too.
    await tester.scrollUntilVisible(
      find.text('VEHICLE'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Fuel & expenses shows review status', skip: skip != null, (
    tester,
  ) async {
    await _pump(tester, const TripMoneyScreen(tripId: '11'));
    expect(find.text('Adjusted'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.textContaining('Company rate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alerts', skip: skip != null, (tester) async {
    await _pump(tester, const NotificationsScreen());
    expect(find.text('New trip assigned'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mark all read'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tabs and trip navigation', skip: skip != null, (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_LoggedIn.new),
          gpsTrackingProvider.overrideWith(_GpsOn.new),
        ],
        child: Consumer(
          builder: (_, ref, _) => MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: ref.watch(routerProvider),
          ),
        ),
      ),
    );
    await tester.pump(AppConfig.mockDelay * 2);
    await tester.pump(AppConfig.mockDelay * 2);
    expect(find.text('LIVE TRIP'), findsOneWidget);

    // Bottom bar → Alerts, then Profile.
    await tester.tap(find.text('Alerts').last);
    await tester.pumpAndSettle();
    expect(find.text('New trip assigned'), findsOneWidget);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('trips done in'), findsOneWidget);

    // Back to Trips → open the live trip → Fuel & expenses.
    await tester.tap(find.text('Trips'));
    await _settle(tester);
    await tester.tap(find.text('Open trip'));
    await _settle(tester);
    expect(find.text('Trip progress'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing); // full-screen page
    await tester.scrollUntilVisible(
      find.text('Expenses'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Expenses'));
    await _settle(tester);
    expect(find.text('Fuel & expenses'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile', skip: skip != null, (tester) async {
    await _pump(tester, const ProfileScreen());
    expect(find.textContaining('trips done in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
