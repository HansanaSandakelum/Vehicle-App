import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/snackbars.dart';

/// The root widget: connects theme + router + global snackbar key.
class AdeonaDriverApp extends ConsumerWidget {
  const AdeonaDriverApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light, // dark mode: later
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      routerConfig: router,
      // Default: DARK status-bar icons (clock, battery) on our light screens.
      // Screens without an AppBar (Login, Home) need this; the Splash screen
      // overrides it with white icons for its teal background.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
