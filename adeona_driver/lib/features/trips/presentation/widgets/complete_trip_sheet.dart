import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/location/geo_point.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/decimal_input_formatter.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../gps/presentation/widgets/location_capture_tile.dart';
import '../../data/models/trip.dart';
import '../../data/models/trip_stop.dart';
import '../providers/trip_stops_provider.dart';
import '../providers/trips_provider.dart';
import 'odometer_widgets.dart';

/// End odometer rules: a number, not less than the start mileage, and not
/// less than the highest reading recorded at a stop.
/// Top-level (not inside a widget) so it is easy to unit-test.
String? validateEndOdometer(
  String? value,
  double? startMileage, {
  double? lastStopOdometer,
}) {
  final basic = Validators.positiveNumber(value, 'the end odometer reading');
  if (basic != null) return basic;
  final end = double.parse(value!.trim());
  if (startMileage != null && end < startMileage) {
    return 'Cannot be less than the start mileage (${AppFormat.meter(startMileage)})';
  }
  if (lastStopOdometer != null && end < lastStopOdometer) {
    return 'Cannot be less than your last stop (${AppFormat.meter(lastStopOdometer)})';
  }
  return null;
}

/// Opens the End/Complete Trip sheet. Returns true if the trip was completed.
Future<bool> showCompleteTripSheet(BuildContext context, Trip trip) async {
  final done = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CompleteTripSheet(trip: trip),
  );
  return done ?? false;
}

class _CompleteTripSheet extends ConsumerStatefulWidget {
  const _CompleteTripSheet({required this.trip});
  final Trip trip;

  @override
  ConsumerState<_CompleteTripSheet> createState() => _CompleteTripSheetState();
}

class _CompleteTripSheetState extends ConsumerState<_CompleteTripSheet> {
  final _formKey = GlobalKey<FormState>();
  final _end = TextEditingController();
  GeoPoint? _location;
  bool _saving = false;
  bool _showLiveErrors = false;
  String? _error;

  double? get _start => widget.trip.startMileage;

  @override
  void dispose() {
    _end.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _showLiveErrors = true);
      return;
    }
    final end = double.parse(_end.text.trim());
    final km = _start == null ? null : end - _start!;

    // Step 2: confirm, showing exactly what will be saved.
    final ok = await showConfirmDialog(
      context,
      title: 'Complete ${widget.trip.tripNumber}?',
      message: [
        'End odometer: ${AppFormat.km(end)}',
        if (km != null) 'Distance travelled: ${AppFormat.km(km)}',
        'End location: ${_location == null ? 'not captured' : 'captured'}',
        if (km != null && km > unusualTripKm)
          '\n⚠ That is a very long trip. Please check the reading.',
        '\nLocation sharing will stop. This cannot be undone.',
      ].join('\n'),
      confirmLabel: 'Complete',
      cancelLabel: 'Go back',
    );
    if (!ok || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(tripsProvider.notifier)
          .completeTrip(widget.trip, endMileage: end, location: _location);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not complete the trip. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lastStop = ref
        .watch(tripStopsProvider(widget.trip.id))
        .value
        ?.maxOdometer;
    final readings = [?_start, ?lastStop];
    final minimum = readings.isEmpty
        ? null
        : readings.reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _formKey,
          autovalidateMode: _showLiveErrors
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Complete trip', style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${widget.trip.tripNumber} · ${widget.trip.destination}',
                style: text.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              if (_error != null) ...[
                ErrorBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              OdometerInfoRow(label: 'Start mileage', km: _start),
              if (lastStop != null) ...[
                const SizedBox(height: 8),
                OdometerInfoRow(
                  label: 'Last stop',
                  km: lastStop,
                  icon: Icons.location_on_outlined,
                ),
              ],
              const SizedBox(height: 16),
              const FieldLabel('End location'),
              const SizedBox(height: 8),
              LocationCaptureTile(
                enabled: !_saving,
                onChanged: (p) => _location = p,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'End odometer reading',
                isRequired: true,
                controller: _end,
                hint: minimum == null
                    ? 'e.g. 125545'
                    : 'At least ${AppFormat.meter(minimum)}',
                suffixText: 'km',
                prefixIcon: Icons.speed_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalInputFormatter(decimals: 1)],
                textInputAction: TextInputAction.done,
                enabled: !_saving,
                validator: (v) =>
                    validateEndOdometer(v, _start, lastStopOdometer: lastStop),
                onFieldSubmitted: (_) => _submit(),
              ),
              KmPreview(controller: _end, start: _start),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Complete Trip',
                icon: Icons.flag_rounded,
                isLoading: _saving,
                loadingLabel: 'Completing...',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
