import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/widgets/friendly_error_widget.dart';

/// App entry point.
void main() {
  // Needed before using plugins (secure storage etc.) at startup.
  WidgetsFlutterBinding.ensureInitialized();

  // Lets the background GPS service send messages to the app (Phase 8).
  FlutterForegroundTask.initCommunicationPort();

  // Drivers use the phone upright on a dashboard mount: portrait only.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  _setUpErrorHandling();

  // ProviderScope stores the state of every Riverpod provider.
  // It must wrap the whole app.
  runApp(const ProviderScope(child: AdeonaDriverApp()));
}

/// Safety nets so an unexpected bug never shows a scary red screen or
/// silently kills the app.
void _setUpErrorHandling() {
  // 1) Errors while building widgets → friendly message in release builds
  //    (debug builds keep Flutter's detailed red screen for developers).
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const FriendlyErrorWidget();
  }

  // 2) Errors inside the Flutter framework (layout, painting, ...).
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // prints in debug; quiet in release
    // TODO(later): send to a crash reporter (e.g. Firebase Crashlytics).
  };

  // 3) Any other uncaught error (e.g. a Future that failed with no catch).
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) debugPrint('Uncaught error: $error\n$stack');
    // TODO(later): send to a crash reporter.
    return true; // "handled": don't crash the app
  };
}
