import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_title.dart';
import '../../data/models/journey_entry.dart';
import '../providers/log_sheet_provider.dart';
import 'journey_entry_card.dart';

/// "Journey / meter entries" list with delete (confirm first).
class JourneyEntriesSection extends ConsumerStatefulWidget {
  const JourneyEntriesSection({
    super.key,
    required this.tripId,
    required this.journeys,
    required this.totalKm,
    required this.editable,
  });

  final String tripId;
  final List<JourneyEntry> journeys;
  final double totalKm;
  final bool editable;

  @override
  ConsumerState<JourneyEntriesSection> createState() =>
      _JourneyEntriesSectionState();
}

class _JourneyEntriesSectionState extends ConsumerState<JourneyEntriesSection> {
  final Set<String> _deleting = {}; // ids being deleted right now

  Future<void> _delete(JourneyEntry entry) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this entry?',
      message:
          '${entry.details}\n'
          '${AppFormat.meter(entry.startMeter)} → ${AppFormat.meter(entry.endMeter)} '
          '(${AppFormat.km(entry.totalKm)})',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _deleting.add(entry.id!));
    try {
      await ref
          .read(logSheetProvider(widget.tripId).notifier)
          .deleteJourney(entry.id!);
      AppSnackbar.success('Entry deleted');
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (_) {
      AppSnackbar.error('Could not delete the entry. Please try again.');
    } finally {
      if (mounted) setState(() => _deleting.remove(entry.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Journey / meter entries',
          trailing: AppFormat.km(widget.totalKm),
        ),
        if (widget.journeys.isEmpty)
          _EmptyHint(
            widget.editable
                ? 'No journeys yet. Tap "Add journey" to record your meter readings.'
                : 'No journeys were recorded for this trip.',
          )
        else
          for (final entry in widget.journeys) ...[
            JourneyEntryCard(
              entry: entry,
              isDeleting: _deleting.contains(entry.id),
              onDelete: widget.editable && entry.id != null
                  ? () => _delete(entry)
                  : null,
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

/// Small dashed-looking box used when a section has no rows.
class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}
