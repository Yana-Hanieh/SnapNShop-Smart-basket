import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/basket_device.dart';

import '../basket_settings_style.dart';

/// Tile, pill and text colours for each basket status.
({Color tile, Color pill, Color text}) _colorsFor(DeviceStatus status) =>
    switch (status) {
      DeviceStatus.online => (
        tile: AppColors.sage,
        pill: AppColors.sage,
        text: SettingsColors.onlineText,
      ),
      DeviceStatus.attention => (
        tile: AppColors.butter,
        pill: AppColors.butter,
        text: SettingsColors.attentionText,
      ),
      DeviceStatus.offline => (
        tile: AppColors.lavender,
        pill: SettingsColors.offlinePill,
        text: SettingsColors.offlineText,
      ),
    };

/// One basket: colour tile, name and place, status and the "..." button.
class DeviceRow extends StatelessWidget {
  const DeviceRow({
    super.key,
    required this.device,
    this.showDivider = true,
    this.onOptions,
  });

  final BasketDevice device;
  final bool showDivider;
  final VoidCallback? onOptions;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(device.status);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: colors.tile,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.id,
                      style: settingsText(
                        10,
                        15,
                        SettingsColors.ink,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      device.location,
                      style: settingsText(8, 12, SettingsColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 72),
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: _StatusPill(
                    label: device.status.label,
                    color: colors.pill,
                    textColor: colors.text,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              _OptionsButton(deviceId: device.id, onPressed: onOptions),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: hairline,
            thickness: hairline,
            indent: 13,
            endIndent: 13,
            color: SettingsColors.rowDivider,
          ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label, style: settingsText(8, 12, textColor)),
        ],
      ),
    );
  }
}

class _OptionsButton extends StatelessWidget {
  const _OptionsButton({required this.deviceId, this.onPressed});

  final String deviceId;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Options for $deviceId',
      child: SizedBox.square(
        dimension: 35,
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
            side: const BorderSide(
              color: SettingsColors.divider,
              width: hairline,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(child: SvgPicture.asset('assets/icons/more.svg')),
          ),
        ),
      ),
    );
  }
}
