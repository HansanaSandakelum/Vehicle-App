import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../trips/data/models/trip.dart';
import '../../../trips/presentation/widgets/trip_info_strip.dart';
import '../../data/models/inspection_checkpoint.dart';
import '../../data/models/inspection_result.dart';
import '../../data/repository/inspection_repository.dart';
import '../providers/inspection_provider.dart';
import 'checkpoint_tile.dart';
import 'inspection_summary_card.dart';

/// The editable inspection. Starts from [initial] (loaded from the server)
/// and keeps the driver's changes locally until "Save Inspection".
class InspectionForm extends ConsumerStatefulWidget {
  const InspectionForm({
    super.key,
    required this.trip,
    required this.initial,
    required this.readOnly,
  });

  final Trip trip;
  final InspectionResult initial;
  final bool readOnly;

  @override
  ConsumerState<InspectionForm> createState() => _InspectionFormState();
}

class _InspectionFormState extends ConsumerState<InspectionForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<InspectionCheckpoint, bool> _checks = {
    ...widget.initial.checks,
  };
  late final TextEditingController _remarks = TextEditingController(
    text: widget.initial.remarks ?? '',
  );
  bool _saving = false;
  bool _hasChanges = false;
  bool _showMissing = false;
  bool _showLiveErrors = false; // after a failed save, re-check while typing

  int get _faults => _checks.values.where((passed) => !passed).length;
  int get _total => InspectionResult.total;

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  void _toggle(InspectionCheckpoint c) {
    HapticFeedback.selectionClick(); // tiny vibration = "tap registered"
    setState(() {
      final current = _checks[c];
      _checks[c] = current == null ? true : !current; // null→PASS, then toggle
      _hasChanges = true;
    });
  }

  void _markRemainingPass() {
    setState(() {
      for (final c in InspectionCheckpoint.values) {
        _checks.putIfAbsent(c, () => true);
      }
      _hasChanges = true;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final missing = _total - _checks.length;
    if (missing > 0) {
      setState(() => _showMissing = true);
      AppSnackbar.error(
        'Check all $_total points first ($missing left, shown in amber).',
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _showLiveErrors = true);
      AppSnackbar.error('Please describe the faults in the remarks.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(inspectionRepositoryProvider)
          .save(
            InspectionResult(
              tripId: widget.trip.id,
              checks: Map.of(_checks),
              remarks: _remarks.text.trim().isEmpty
                  ? null
                  : _remarks.text.trim(),
            ),
          );
      // Trip details shows the inspection status: reload it.
      ref.invalidate(inspectionProvider(widget.trip.id));
      if (!mounted) return;
      AppSnackbar.success(
        _faults == 0
            ? 'Inspection saved: all $_total passed'
            : 'Inspection saved with $_faults ${_faults == 1 ? 'fault' : 'faults'}',
      );
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (_) {
      AppSnackbar.error('Could not save the inspection. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Discard inspection changes?',
      message: 'The checks you changed will not be saved.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editable = !widget.readOnly && !_saving;
    final inspectedAt = widget.initial.inspectedAt;
    return PopScope(
      canPop: !_hasChanges && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: Form(
        key: _formKey,
        onChanged: () {
          if (!_hasChanges) setState(() => _hasChanges = true);
        },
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
            TripInfoStrip(
              items: [
                TripInfoItem(
                  Icons.confirmation_number_outlined,
                  'Trip',
                  widget.trip.tripNumber,
                ),
                TripInfoItem(
                  Icons.directions_car_outlined,
                  'Vehicle',
                  widget.trip.vehicle.number,
                ),
                TripInfoItem(
                  Icons.event_available_outlined,
                  'Last saved',
                  inspectedAt == null ? 'Not yet' : AppFormat.date(inspectedAt),
                ),
              ],
            ),
            const SizedBox(height: 20),
            InspectionSummaryCard(
              checked: _checks.length,
              faults: _faults,
              total: _total,
              onMarkRemainingPass: editable && _checks.length < _total
                  ? _markRemainingPass
                  : null,
            ),
            const SizedBox(height: 24),
            SectionTitle(
              widget.readOnly ? 'Checkpoints' : 'Checkpoints · tap to change',
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _total,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 124, // fixed tile height
              ),
              itemBuilder: (_, i) {
                final c = InspectionCheckpoint.values[i];
                return CheckpointTile(
                  checkpoint: c,
                  state: _checks[c],
                  highlightMissing: _showMissing,
                  onTap: editable ? () => _toggle(c) : null,
                );
              },
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Faults reported / officer remarks',
              isRequired: _faults > 0 && !widget.readOnly,
              controller: _remarks,
              hint: _faults > 0
                  ? 'Describe each fault, e.g. "Spare wheel flat"'
                  : 'Optional remarks',
              maxLines: 4,
              enabled: editable,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => _faults > 0
                  ? Validators.required(v, 'the fault details')
                  : null,
            ),
            const SizedBox(height: 28),
            if (widget.readOnly)
              const _ReadOnlyNotice()
            else
              PrimaryButton(
                label: 'Save Inspection',
                icon: Icons.check_rounded,
                isLoading: _saving,
                loadingLabel: 'Saving...',
                onPressed: _save,
              ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyNotice extends StatelessWidget {
  const _ReadOnlyNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This trip is completed, so the inspection is view-only.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
