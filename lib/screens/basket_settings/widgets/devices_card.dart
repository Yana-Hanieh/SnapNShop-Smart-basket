import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/basket_device.dart';

import '../basket_settings_style.dart';
import 'device_row.dart';

/// "Smart basket devices" card: heading, action buttons and the basket list.
class DevicesCard extends StatelessWidget {
  const DevicesCard({
    super.key,
    required this.devices,
    this.onRefresh,
    this.onAddDevice,
    this.onDeviceOptions,
  });

  final List<BasketDevice> devices;
  final VoidCallback? onRefresh;
  final VoidCallback? onAddDevice;
  final ValueChanged<BasketDevice>? onDeviceOptions;

  static const _bottomLine = BoxDecoration(
    border: Border(
      bottom: BorderSide(color: SettingsColors.divider, width: hairline),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: SettingsColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: SettingsColors.cardBorder, width: hairline),
        boxShadow: const [
          BoxShadow(
            color: SettingsColors.cardShadow,
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _bottomLine,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart basket devices',
                  style: settingsText(
                    12.5,
                    18.75,
                    SettingsColors.ink,
                    weight: FontWeight.w700,
                    letterSpacing: -0.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Monitor and configure connected basket hardware.',
                  style: settingsText(9.5, 14.25, SettingsColors.muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: _bottomLine,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                _ActionButton(
                  label: 'Refresh',
                  icon: 'assets/icons/refresh.svg',
                  color: AppColors.pistachio,
                  borderColor: SettingsColors.refreshBorder,
                  textColor: SettingsColors.refreshText,
                  onPressed: onRefresh,
                ),
                _ActionButton(
                  label: 'Add device',
                  icon: 'assets/icons/plus.svg',
                  color: AppColors.lavender,
                  borderColor: SettingsColors.addBorder,
                  textColor: SettingsColors.addText,
                  onPressed: onAddDevice,
                ),
              ],
            ),
          ),
          for (final (i, device) in devices.indexed)
            DeviceRow(
              device: device,
              showDivider: i < devices.length - 1,
              onOptions: onDeviceOptions == null
                  ? null
                  : () => onDeviceOptions!(device),
            ),
        ],
      ),
    );
  }
}

/// Small button with an icon, used above the basket list.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.borderColor,
    required this.textColor,
    this.onPressed,
  });

  final String label;
  final String icon;
  final Color color;
  final Color borderColor;
  final Color textColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: borderColor, width: hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 13 + hairline),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(icon),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: settingsText(
                    10.5,
                    15.75,
                    textColor,
                    weight: FontWeight.w600,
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
