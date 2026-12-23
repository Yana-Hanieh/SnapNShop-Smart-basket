import 'package:snapnshop/models/basket_activity.dart';

/// Placeholder activity, used until the app reads real basket events.
const sampleBasketEvents = [
  BasketEvent(
    kind: ActivityKind.success,
    title: 'Checkout completed',
    details: '14 products recognized',
    timeLabel: 'Just now',
  ),
  BasketEvent(
    kind: ActivityKind.success,
    title: 'Device reconnected',
    details: 'Connection restored successfully',
    timeLabel: '8 min ago',
  ),
  BasketEvent(
    kind: ActivityKind.attention,
    title: 'Recognition review',
    details: 'Unknown item requires staff review',
    timeLabel: '15 min ago',
  ),
  BasketEvent(
    kind: ActivityKind.update,
    title: 'Basket activated',
    details: 'Customer session started',
    timeLabel: '22 min ago',
  ),
  BasketEvent(
    kind: ActivityKind.attention,
    title: 'Low battery',
    details: 'Battery level dropped below 15%',
    timeLabel: '34 min ago',
  ),
  BasketEvent(
    kind: ActivityKind.update,
    title: 'Software updated',
    details: 'Recognition model v4.8 installed',
    timeLabel: '1 hr ago',
  ),
];

const sampleNetworkSummary = NetworkSummary(
  onlineDevices: 41,
  totalDevices: 48,
  eventsToday: 1284,
  needsAttention: 3,
  averageSession: Duration(minutes: 18, seconds: 42),
);
