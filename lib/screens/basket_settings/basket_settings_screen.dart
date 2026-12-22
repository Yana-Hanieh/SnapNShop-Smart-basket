import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/basket_device.dart';

import 'basket_settings_style.dart';
import 'widgets/devices_card.dart';
import 'widgets/settings_header.dart';

/// Basket settings screen: lists the connected smart baskets and their status.
class BasketSettingsScreen extends StatelessWidget {
  const BasketSettingsScreen({
    super.key,
    required this.devices,
    this.onNotifications,
    this.onRefresh,
    this.onAddDevice,
    this.onDeviceOptions,
  });

  final List<BasketDevice> devices;
  final VoidCallback? onNotifications;
  final VoidCallback? onRefresh;
  final VoidCallback? onAddDevice;

  /// Called when the "..." button of a basket is tapped.
  final ValueChanged<BasketDevice>? onDeviceOptions;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: SettingsColors.page,
        body: ColoredBox(
          color: SettingsColors.statusBar,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                SettingsHeader(onNotifications: onNotifications),
                Expanded(
                  child: ColoredBox(
                    color: SettingsColors.page,
                    child: SingleChildScrollView(
                      child: Container(
                        width: double.infinity,
                        color: SettingsColors.section,
                        padding: const EdgeInsets.fromLTRB(10, 69.25, 10, 28),
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 660),
                          child: DevicesCard(
                            devices: devices,
                            onRefresh: onRefresh,
                            onAddDevice: onAddDevice,
                            onDeviceOptions: onDeviceOptions,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
