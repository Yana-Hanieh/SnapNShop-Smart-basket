import 'package:snapnshop/models/basket_device.dart';

/// Placeholder baskets, used until the app reads real devices.
const sampleDevices = [
  BasketDevice(
    id: 'SB-024',
    location: 'Entrance A',
    status: DeviceStatus.online,
  ),
  BasketDevice(
    id: 'SB-019',
    location: 'Entrance B',
    status: DeviceStatus.online,
  ),
  BasketDevice(
    id: 'SB-007',
    location: 'Checkout zone',
    status: DeviceStatus.attention,
  ),
  BasketDevice(
    id: 'SB-038',
    location: 'Entrance A',
    status: DeviceStatus.online,
  ),
  BasketDevice(
    id: 'SB-012',
    location: 'Charging bay',
    status: DeviceStatus.offline,
  ),
];
