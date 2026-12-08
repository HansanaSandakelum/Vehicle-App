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
import '../providers/trips_provider.dart';

/// Start odometer: required, a positive number.
String? validateStartOdometer(String? value) =>
    Validators.positiveNumber(value, 'the start odometer reading');

/// Opens the Start Trip sheet. Returns true if the trip was started.
Future<bool> showStartTripSheet(BuildContext context, Trip trip) async {
  final started = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _StartTripSheet(trip: trip),
  );
  return started ?? false;
}

class _StartTripSheet extends ConsumerStatefulWidget {
  const _StartTripSheet({required this.trip});
  final Trip trip;

  @override
  ConsumerState<_StartTripSheet> createState() => _StartTripSheetState();
}

class _StartTripSheetState extends ConsumerState<_StartTripSheet> {
  final _formKey = GlobalKey<FormState>();
  final _odometer = TextEditingController();
  GeoPoint? _location;
  bool _saving = false;
  bool _showLiveErrors = false;
  String? _error;

  @override
  void dispose() {
    _odometer.dispose();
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
    final start = double.parse(_odometer.text.trim());

    final ok = await showConfirmDialog(
      context,
      title: 'Start ${widget.trip.tripNumber}?',
      message: [
        'Start odometer: ${AppFormat.km(start)}',
        'Location: ${_location == null ? 'not captured' : 'captured'}',
        '\nLive location sharing will turn on for this trip.',
      ].join('\n'),
      confirmLabel: 'Start',
      cancelLabel: 'Go back',
    );
    if (!ok || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(tripsProvider.notifier)
          .startTrip(widget.trip, startMileage: start, location: _location);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not start the trip. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final trip = widget.trip;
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
              Text('Start trip', style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${trip.tripNumber} · ${trip.vehicle.number}\n'
                '${trip.pickupLocation} → ${trip.destination}',
                style: text.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              if (_error != null) ...[
                ErrorBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              const FieldLabel('Start location'),
              const SizedBox(height: 8),
              LocationCaptureTile(
                enabled: !_saving,
                onChanged: (p) => _location = p,
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Start odometer reading',
                isRequired: true,
                controller: _odometer,
                hint: 'e.g. 125430',
                suffixText: 'km',
                prefixIcon: Icons.speed_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalInputFormatter(decimals: 1)],
                textInputAction: TextInputAction.done,
                enabled: !_saving,
                validator: validateStartOdometer,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Start Trip',
                icon: Icons.play_arrow_rounded,
                isLoading: _saving,
                loadingLabel: 'Starting...',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
