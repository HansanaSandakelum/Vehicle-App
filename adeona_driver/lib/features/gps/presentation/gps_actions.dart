import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/location/location_service.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/snackbars.dart';
import '../../trips/data/models/trip.dart';
import '../data/models/gps_point.dart';
import '../data/repository/gps_repository.dart';
import 'location_guard.dart';
import 'providers/gps_tracking_provider.dart';

/// "GPS Ping" button: get current location → send → "Location shared".
Future<void> sendGpsPing(BuildContext context, WidgetRef ref, Trip trip) async {
  if (!await ensureLocationReady(context) || !context.mounted) return;

  final navigator = Navigator.of(context, rootNavigator: true);
  _showProgress(context, 'Getting your location...');
  try {
    final position = await LocationService.current();
    await ref
        .read(gpsRepositoryProvider)
        .sendPing(GpsPoint.fromPosition(trip.id, position, source: 'manual'));
    navigator.pop();
    AppSnackbar.success('Location shared');
  } on TimeoutException {
    navigator.pop();
    AppSnackbar.error('No GPS signal. Move to an open area and try again.');
  } on ApiException catch (e) {
    navigator.pop();
    AppSnackbar.error(e.message);
  } catch (_) {
    navigator.pop();
    AppSnackbar.error('Could not share your location. Please try again.');
  }
}

/// Turn ON 5-minute background sharing for [trip] (asks for permissions).
Future<void> enableTracking(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
) async {
  if (!await ensureLocationReady(context) || !context.mounted) return;
  final ok = await ref.read(gpsTrackingProvider.notifier).start(trip);
  if (ok) {
    AppSnackbar.success('Live location sharing is on');
  } else {
    AppSnackbar.error('Could not start location sharing. Please try again.');
  }
}

/// Non-dismissible "please wait" dialog.
void _showProgress(BuildContext context, String message) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 18),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    ),
  );
}
