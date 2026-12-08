import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../trips/data/models/trip.dart';
import '../../../trips/data/models/trip_action.dart';
import '../../../trips/presentation/providers/trips_provider.dart';
import '../../data/models/fuel_entry.dart';
import '../../data/repository/fuel_repository.dart';
import '../widgets/fuel_form_fields.dart';
import '../widgets/fuel_trip_header.dart';
import '../widgets/slip_photo_field.dart';

/// Log a fuel fill-up for an In Progress trip.
class LogFuelScreen extends ConsumerStatefulWidget {
  const LogFuelScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<LogFuelScreen> createState() => _LogFuelScreenState();
}

class _LogFuelScreenState extends ConsumerState<LogFuelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _station = TextEditingController();
  final _litres = TextEditingController();
  final _cost = TextEditingController();

  FillType _fillType = FillType.additional;
  XFile? _photo;
  bool _saving = false;
  double? _progress; // 0.0–1.0 while uploading
  bool _hasChanges = false; // used to warn before leaving
  bool _showLiveErrors = false; // after a failed save, re-check while typing

  @override
  void dispose() {
    for (final c in [_station, _litres, _cost]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
  }

  String? _clean(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _submit(Trip trip) async {
    if (_saving) return; // no double submit
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _showLiveErrors = true);
      AppSnackbar.error('Please fix the highlighted fields.');
      return;
    }
    if (_photo == null) {
      final goOn = await showConfirmDialog(
        context,
        title: 'No slip photo',
        message: 'Save this fuel record without a photo of the fuel slip?',
        confirmLabel: 'Save anyway',
        cancelLabel: 'Add photo',
      );
      if (!goOn || !mounted) return;
    }

    setState(() {
      _saving = true;
      _progress = null;
    });
    final entry = FuelEntry(
      tripId: trip.id,
      fillType: _fillType,
      litres: double.parse(_litres.text),
      totalCost: double.parse(_cost.text),
      stationName: _clean(_station),
      slipPhotoPath: _photo?.path,
    );
    try {
      await ref
          .read(fuelRepositoryProvider)
          .saveFuel(
            entry,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      // Reload the fuel list (Trip details / Fuel & expenses screens).
      ref.invalidate(tripFuelProvider(entry.tripId));
      if (!mounted) return;
      AppSnackbar.success('Fuel record saved for ${trip.tripNumber}');
      // Navigator.pop is not blocked by PopScope (only the back button is).
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (_) {
      AppSnackbar.error('Could not save the fuel record. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Back button pressed with unsaved changes → ask first.
  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Discard this fuel entry?',
      message: 'The details you entered will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripByIdProvider(widget.tripId));
    return Scaffold(
      appBar: AppBar(title: const Text('Log Fuel')),
      body: trip == null
          ? const Center(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Trip not found',
                message: 'Go back and open the trip again.',
              ),
            )
          : !TripAction.allowedFor(trip.status).contains(TripAction.fuel)
          ? const Center(
              child: EmptyState(
                icon: Icons.block_rounded,
                title: 'Fuel logging not available',
                message: 'Fuel can only be logged while a trip is In Progress.',
              ),
            )
          : _buildForm(trip),
    );
  }

  Widget _buildForm(Trip trip) {
    final percent = ((_progress ?? 0) * 100).round();
    // PopScope: intercepts the back button/gesture while there are changes.
    return PopScope(
      canPop: !_hasChanges && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: Form(
        key: _formKey,
        onChanged: _markChanged,
        // Before the first save attempt: no red errors while typing.
        // After a failed attempt: each field re-checks as you fix it.
        autovalidateMode: _showLiveErrors
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.pagePadding,
            8,
            AppDimens.pagePadding,
            40,
          ),
          children: [
            FuelTripHeader(trip: trip),
            const SizedBox(height: 24),
            FuelFormFields(
              fillType: _fillType,
              onFillTypeChanged: (t) => setState(() => _fillType = t),
              station: _station,
              litres: _litres,
              cost: _cost,
              tankCapacity: trip.vehicle.tankCapacityLitres,
              enabled: !_saving,
            ),
            const SizedBox(height: 24),
            SlipPhotoField(
              photo: _photo,
              enabled: !_saving,
              onChanged: (file) => setState(() {
                _photo = file;
                _hasChanges = true;
              }),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Save Fuel Record',
              icon: Icons.check_rounded,
              isLoading: _saving,
              loadingLabel: _photo != null && _progress != null
                  ? 'Uploading $percent%'
                  : 'Saving...',
              onPressed: () => _submit(trip),
            ),
          ],
        ),
      ),
    );
  }
}
