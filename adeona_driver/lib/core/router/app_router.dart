import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/expenses/presentation/screens/add_expense_screen.dart';
import '../../features/fuel/presentation/screens/log_fuel_screen.dart';
import '../../features/inspection/presentation/screens/inspection_screen.dart';
import '../../features/log_sheet/presentation/screens/log_sheet_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/trips/presentation/screens/home_screen.dart';
import '../../features/trips/presentation/screens/trip_details_screen.dart';
import '../../features/trips/presentation/screens/trip_money_screen.dart';
import 'main_shell.dart';

/// Route paths as constants, so we never mistype a string.
class AppRoutes {
  AppRoutes._();
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/';
  static const String profile = '/profile';
  static const String alerts = '/alerts';

  /// e.g. tripDetails('12') → '/trips/12'
  static String tripDetails(String tripId) => '/trips/$tripId';

  /// '/trips/12/fuel'
  static String fuel(String tripId) => '/trips/$tripId/fuel';

  /// '/trips/12/expense'
  static String expense(String tripId) => '/trips/$tripId/expense';

  /// '/trips/12/inspection'
  static String inspection(String tripId) => '/trips/$tripId/inspection';

  /// '/trips/12/log-sheet'
  static String logSheet(String tripId) => '/trips/$tripId/log-sheet';

  /// '/trips/12/money' (fuel & expenses with review status)
  static String money(String tripId) => '/trips/$tripId/money';
}

/// The app's navigation map + LOGIN GUARD.
///
/// `redirect` runs before every navigation AND whenever [refreshListenable]
/// changes. So when the auth status flips (login, logout, 401), the user is
/// moved to the right screen automatically. No manual navigation is needed.
final routerProvider = Provider<GoRouter>((ref) {
  // Bridge between Riverpod and go_router: go_router listens to a
  // ValueNotifier, which we keep in sync with authProvider's status.
  final authStatus = ValueNotifier<AuthStatus>(ref.read(authProvider).status);
  ref.listen(authProvider, (_, next) => authStatus.value = next.status);
  ref.onDispose(authStatus.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authStatus,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final status = authStatus.value;
      final location = state.matchedLocation;

      // 1. Still checking the saved session → stay on splash.
      if (status == AuthStatus.unknown) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      // 2. Not logged in → only the login screen is allowed.
      if (status == AuthStatus.unauthenticated) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }

      // 3. Logged in → never show splash/login again.
      if (location == AppRoutes.splash || location == AppRoutes.login) {
        return AppRoutes.home;
      }
      return null; // null = "go where you wanted"
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      // The three main tabs, with the bottom bar (see MainShell).
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.alerts,
                builder: (_, _) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // ":tripId" is a placeholder filled from the URL, e.g. /trips/12
      GoRoute(
        path: '/trips/:tripId',
        builder: (_, state) =>
            TripDetailsScreen(tripId: state.pathParameters['tripId']!),
        // Child routes: /trips/12/fuel opens ON TOP of trip details,
        // so the back button returns to the trip.
        routes: [
          GoRoute(
            path: 'fuel',
            builder: (_, state) =>
                LogFuelScreen(tripId: state.pathParameters['tripId']!),
          ),
          GoRoute(
            path: 'expense',
            builder: (_, state) =>
                AddExpenseScreen(tripId: state.pathParameters['tripId']!),
          ),
          GoRoute(
            path: 'inspection',
            builder: (_, state) =>
                InspectionScreen(tripId: state.pathParameters['tripId']!),
          ),
          GoRoute(
            path: 'log-sheet',
            builder: (_, state) =>
                LogSheetScreen(tripId: state.pathParameters['tripId']!),
          ),
          GoRoute(
            path: 'money',
            builder: (_, state) =>
                TripMoneyScreen(tripId: state.pathParameters['tripId']!),
          ),
        ],
      ),
    ],
  );
});
