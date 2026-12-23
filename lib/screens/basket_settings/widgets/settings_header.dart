import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

import '../basket_settings_style.dart';

/// "Settings" title with the notifications bell on the right.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key, this.onNotifications});

  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      color: SettingsColors.section,
      // The bell sits 8px further in than the title, as in the design.
      padding: const EdgeInsets.fromLTRB(12, 9, 20, 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Settings',
              style: settingsText(
                21,
                23.1,
                SettingsColors.ink,
                weight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
            ),
          ),
          _BellButton(onPressed: onNotifications),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Notifications',
      child: Opacity(
        opacity: 0.69,
        child: SizedBox.square(
          dimension: 40,
          child: Material(
            color: AppColors.lavender,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Stack(
                children: [
                  Center(child: SvgPicture.asset('assets/icons/bell.svg')),
                  Positioned(
                    left: 25,
                    top: 6,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: SettingsColors.offlineText,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 1.27),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
