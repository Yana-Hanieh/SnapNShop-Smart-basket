enum DeviceStatus {
  online('Online'),
  attention('Attention'),
  offline('Offline');

  const DeviceStatus(this.label);

  final String label;
}

/// A smart basket connected to the store.
class BasketDevice {
  const BasketDevice({
    required this.id,
    required this.location,
    required this.status,
  });

  final String id;
  final String location;
  final DeviceStatus status;
}
