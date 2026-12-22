import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

import '../../product_management/widgets/icon_tile_button.dart';
import '../basket_activity_style.dart';

/// "Basket activity" title with the export and notifications buttons.
class ActivityHeader extends StatelessWidget {
  const ActivityHeader({super.key, this.onExport, this.onNotifications});

  /// Called with the export button's place on the screen.
  final ValueChanged<Rect>? onExport;
  final VoidCallback? onNotifications;

  static const _buttonSize = Size.square(42);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(27, 8, 17, 8),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              // The title sits slightly lower than the buttons in the design.
              padding: const EdgeInsets.only(top: 5),
              child: Text('Basket activity', style: ActivityText.title),
            ),
          ),
          const SizedBox(width: 8),
          Builder(
            builder: (context) => IconTileButton(
              tooltip: 'Export activity',
              icon: 'assets/icons/activity_download.svg',
              color: AppColors.lavender,
              size: _buttonSize,
              radius: 13,
              onPressed: onExport == null
                  ? null
                  : () {
                      final box = context.findRenderObject()! as RenderBox;
                      onExport!(box.localToGlobal(Offset.zero) & box.size);
                    },
            ),
          ),
          const SizedBox(width: 7),
          Stack(
            children: [
              IconTileButton(
                tooltip: 'Notifications',
                icon: 'assets/icons/activity_bell.svg',
                color: AppColors.lavender,
                size: _buttonSize,
                radius: 13,
                onPressed: onNotifications,
              ),
              Positioned(
                left: 23.2,
                top: 8,
                child: IgnorePointer(
                  child: Container(
                    width: 9.8,
                    height: 9.8,
                    decoration: BoxDecoration(
                      color: ActivityColors.badge,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.lavender, width: 1.9),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
