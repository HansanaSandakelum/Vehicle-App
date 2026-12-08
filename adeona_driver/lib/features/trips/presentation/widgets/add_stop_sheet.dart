import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/location/geo_point.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/decimal_input_formatter.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../gps/presentation/widgets/location_capture_tile.dart';
import '../../data/models/trip.dart';
import '../../data/models/trip_stop.dart';
import '../providers/trip_stops_provider.dart';

/// Stop odometer: OPTIONAL, but if given it can't go backwards.
String? validateStopOdometer(String? value, {double? minimum}) {
  if (value == null || value.trim().isEmpty) return null;
  final basic = Validators.positiveNumber(value, 'the odometer reading');
  if (basic != null) return basic;
  if (minimum != null && double.parse(value.trim()) < minimum) {
    return 'Cannot be less than ${AppFormat.meter(minimum)}';
  }
  return null;
}

/// Opens the Add Stop sheet. Returns true if a stop was saved.
Future<bool> showAddStopSheet(BuildContext context, Trip trip) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AddStopSheet(trip: trip),
  );
  return saved ?? false;
}

class _AddStopSheet extends ConsumerStatefulWidget {
  const _AddStopSheet({required this.trip});
  final Trip trip;

  @override
  ConsumerState<_AddStopSheet> createState() => _AddStopSheetState();
}

class _AddStopSheetState extends ConsumerState<_AddStopSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _odometer = TextEditingController();
  final _note = TextEditingController();
  GeoPoint? _location;
  bool _saving = false;
  bool _showLiveErrors = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _odometer.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Odometer can't be below the trip start or an earlier stop's reading.
  double? get _minimumOdometer {
    final stops = ref.read(tripStopsProvider(widget.trip.id)).value ?? [];
    final readings = [?widget.trip.startMileage, ?stops.maxOdometer];
    return readings.isEmpty ? null : readings.reduce((a, b) => a > b ? a : b);
  }

  Future<void> _submit() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _showLiveErrors = true);
      return;
    }
    setState(() => _saving = true);
    String? clean(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    try {
      await ref
          .read(tripStopsProvider(widget.trip.id).notifier)
          .add(
            TripStop(
              tripId: widget.trip.id,
              name: _name.text.trim(),
              arrivedAt: DateTime.now(),
              location: _location,
              odometer: double.tryParse(_odometer.text.trim()),
              note: clean(_note),
            ),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save the stop. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final min = _minimumOdometer;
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
              Text('Add stop', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              if (_error != null) ...[
                ErrorBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              AppTextField(
                label: 'Location name',
                isRequired: true,
                controller: _name,
                hint: 'e.g. Kadawatha – guest pickup',
                prefixIcon: Icons.place_outlined,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                enabled: !_saving,
                validator: (v) => Validators.required(v, 'the location name'),
              ),
              const SizedBox(height: 16),
              const FieldLabel('GPS position'),
              const SizedBox(height: 8),
              LocationCaptureTile(
                enabled: !_saving,
                onChanged: (p) => _location = p,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Odometer (optional)',
                controller: _odometer,
                hint: min == null
                    ? 'e.g. 125468'
                    : 'At least ${AppFormat.meter(min)}',
                suffixText: 'km',
                prefixIcon: Icons.speed_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalInputFormatter(decimals: 1)],
                textInputAction: TextInputAction.next,
                enabled: !_saving,
                validator: (v) => validateStopOdometer(v, minimum: min),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Note (optional)',
                controller: _note,
                hint: 'e.g. Picked up 6 guests',
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                enabled: !_saving,
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Save Stop',
                icon: Icons.add_location_alt_rounded,
                isLoading: _saving,
                loadingLabel: 'Saving...',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
