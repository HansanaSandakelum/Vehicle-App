import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/decimal_input_formatter.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/models/journey_entry.dart';

/// Opens the "Add journey" bottom sheet. Returns true if an entry was saved.
Future<bool> showAddJourneySheet(
  BuildContext context, {
  required String tripId,
  required double? suggestedStartMeter,
  required Future<void> Function(JourneyEntry entry) onSave,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true, // lets the sheet grow above the keyboard
    builder: (_) => _AddJourneySheet(
      tripId: tripId,
      suggestedStartMeter: suggestedStartMeter,
      onSave: onSave,
    ),
  );
  return saved ?? false;
}

class _AddJourneySheet extends StatefulWidget {
  const _AddJourneySheet({
    required this.tripId,
    required this.suggestedStartMeter,
    required this.onSave,
  });

  final String tripId;
  final double? suggestedStartMeter;
  final Future<void> Function(JourneyEntry entry) onSave;

  @override
  State<_AddJourneySheet> createState() => _AddJourneySheetState();
}

class _AddJourneySheetState extends State<_AddJourneySheet> {
  final _formKey = GlobalKey<FormState>();
  final _details = TextEditingController();
  // Pre-fill start = last end meter, so the driver only types the end.
  late final _start = TextEditingController(
    text: widget.suggestedStartMeter == null
        ? ''
        : _plain(widget.suggestedStartMeter!),
  );
  final _end = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error; // shown inside the sheet (snackbars hide behind it)
  bool _showLiveErrors = false; // after a failed save, re-check while typing

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _details.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  String? _validateEnd(String? value) {
    final basic = Validators.positiveNumber(value, 'the end meter');
    if (basic != null) return basic;
    final start = double.tryParse(_start.text);
    if (start != null && double.parse(value!) <= start) {
      return 'Must be more than start (${AppFormat.meter(start)})';
    }
    return null;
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
    try {
      await widget.onSave(
        JourneyEntry(
          tripId: widget.tripId,
          date: _date,
          details: _details.text.trim(),
          startMeter: double.parse(_start.text),
          endMeter: double.parse(_end.text),
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save the entry. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const meterKeyboard = TextInputType.numberWithOptions(decimal: true);
    final now = DateTime.now();
    // viewInsets.bottom = keyboard height → keeps fields above the keyboard.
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
              Text(
                'Add journey',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                ErrorBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              AppDateField(
                label: 'Date',
                isRequired: true,
                value: _date,
                firstDate: now.subtract(const Duration(days: 60)),
                lastDate: now, // no future dates
                enabled: !_saving,
                onChanged: (d) => setState(() => _date = d),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Journey details',
                isRequired: true,
                controller: _details,
                hint: 'e.g. Hotel → Temple of the Tooth',
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                enabled: !_saving,
                validator: (v) => Validators.required(v, 'the journey details'),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Start meter',
                      isRequired: true,
                      controller: _start,
                      hint: '0',
                      keyboardType: meterKeyboard,
                      inputFormatters: [DecimalInputFormatter(decimals: 1)],
                      textInputAction: TextInputAction.next,
                      enabled: !_saving,
                      validator: (v) =>
                          Validators.positiveNumber(v, 'the start meter'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'End meter',
                      isRequired: true,
                      controller: _end,
                      hint: '0',
                      keyboardType: meterKeyboard,
                      inputFormatters: [DecimalInputFormatter(decimals: 1)],
                      textInputAction: TextInputAction.done,
                      enabled: !_saving,
                      validator: _validateEnd,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
              _KmPreview(start: _start, end: _end),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save Entry',
                icon: Icons.check_rounded,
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

/// Live "Total: 82 km" under the meter fields.
class _KmPreview extends StatelessWidget {
  const _KmPreview({required this.start, required this.end});
  final TextEditingController start;
  final TextEditingController end;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([start, end]),
      builder: (context, _) {
        final s = double.tryParse(start.text);
        final e = double.tryParse(end.text);
        if (s == null || e == null || e <= s) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: Text(
            'Total: ${AppFormat.km(e - s)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}
