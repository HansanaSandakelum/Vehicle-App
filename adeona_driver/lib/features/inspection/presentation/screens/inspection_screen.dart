import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../trips/presentation/providers/trips_provider.dart';
import '../providers/inspection_provider.dart';
import '../widgets/inspection_form.dart';

/// 16-Point Vehicle-Out Security Inspection.
/// Loads the saved result (GET security-check), then shows the form.
class InspectionScreen extends ConsumerWidget {
  const InspectionScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripByIdProvider(tripId));
    final inspection = ref.watch(inspectionProvider(tripId));

    final Widget body;
    if (trip == null) {
      body = const Center(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Trip not found',
          message: 'Go back and open the trip again.',
        ),
      );
    } else {
      body = inspection.when(
        loading: () => const LoadingView(message: 'Loading inspection...'),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(inspectionProvider(tripId)),
        ),
        data: (result) => InspectionForm(
          trip: trip,
          initial: result,
          // Completed (or cancelled) trips: view only.
          readOnly: trip.status.isHistory,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Vehicle Inspection')),
      body: body,
    );
  }
}
