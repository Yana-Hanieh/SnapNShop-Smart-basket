import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

/// Coloured banner with a white icon box, a bold title and a small line below.
/// Used for "You saved ₺12.00 today" (butter) and "+48 SnapPoints" (lavender).
class HighlightBanner extends StatelessWidget {
  const HighlightBanner({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    this.subtitle,
    this.subtitleColor = AppColors.muted,
  });

  final Color color;
  final Widget icon;
  final String title;
  final String? subtitle;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
            child: icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: subtitleColor),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
