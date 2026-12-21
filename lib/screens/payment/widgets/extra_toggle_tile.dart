import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

/// Row with a coloured icon, two lines of text and an iOS-style switch.
class ExtraToggleTile extends StatelessWidget {
  const ExtraToggleTile({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBackground, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: AppColors.charcoal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.pistachio,
            inactiveTrackColor: AppColors.switchOff,
          ),
        ],
      ),
    );
  }
}
