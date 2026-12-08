import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/inspection_result.dart';
import '../../data/repository/inspection_repository.dart';

/// Loads one trip's inspection: ref.watch(inspectionProvider('12')).
///
/// - FutureProvider: the value comes from a Future (loading/data/error).
/// - autoDispose: forgotten when the screen closes, so opening it again
///   always shows FRESH data from the server.
/// - family: takes a parameter (the trip id).
final inspectionProvider = FutureProvider.autoDispose
    .family<InspectionResult, String>(
      (ref, tripId) => ref.read(inspectionRepositoryProvider).fetch(tripId),
      retry: (_, _) => null, // show the error + Retry button instead
    );
