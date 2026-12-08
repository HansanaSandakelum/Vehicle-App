/// Trip statuses used by the app.
///
/// ⚠️ TODO(api): I don't know the exact strings your API sends. [fromApi]
/// accepts many common spellings ("IN_PROGRESS", "in progress", "started"...).
/// Add yours to the lists below if needed.
enum TripStatus {
  assigned('Assigned'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled'),
  unknown('Unknown');

  const TripStatus(this.label);

  /// Text shown on the status chip.
  final String label;

  /// Completed/cancelled trips go to the "Trip History" tab;
  /// everything else is "Assigned & Active".
  bool get isHistory => this == completed || this == cancelled;

  static TripStatus fromApi(dynamic raw) {
    // "IN_PROGRESS" → "inprogress", "In Progress" → "inprogress"
    final s = (raw ?? '').toString().toLowerCase().replaceAll(
      RegExp('[^a-z]'),
      '',
    );
    const assignedWords = [
      'assigned',
      'scheduled',
      'pending',
      'confirmed',
      'approved',
      'new',
    ];
    const progressWords = [
      'inprogress',
      'started',
      'ongoing',
      'active',
      'running',
      'live',
    ];
    const completedWords = [
      'completed',
      'complete',
      'finished',
      'done',
      'closed',
    ];
    const cancelledWords = ['cancelled', 'canceled', 'rejected'];

    if (assignedWords.contains(s)) return assigned;
    if (progressWords.contains(s)) return inProgress;
    if (completedWords.contains(s)) return completed;
    if (cancelledWords.contains(s)) return cancelled;
    return unknown;
  }
}
