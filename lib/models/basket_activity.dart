/// What an event means for the staff. Also the choices of the activity filter.
enum ActivityKind {
  success('Completed'),
  attention('Needs attention'),
  update('Updates');

  const ActivityKind(this.label);

  final String label;
}

/// Something that happened on a smart basket.
class BasketEvent {
  const BasketEvent({
    required this.kind,
    required this.title,
    required this.details,
    required this.timeLabel,
  });

  final ActivityKind kind;
  final String title;
  final String details;

  /// For example "8 min ago".
  final String timeLabel;
}

/// Figures about all the baskets of the store.
class NetworkSummary {
  const NetworkSummary({
    required this.onlineDevices,
    required this.totalDevices,
    required this.eventsToday,
    required this.needsAttention,
    required this.averageSession,
  });

  final int onlineDevices;
  final int totalDevices;
  final int eventsToday;

  /// Number of baskets that staff should look at.
  final int needsAttention;
  final Duration averageSession;
}
