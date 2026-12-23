import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../product_management_style.dart';

/// Coloured card with an icon tile, a label, a big figure and a short note.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.color,
    required this.tileColor,
    required this.label,
    required this.value,
    required this.note,
    this.boldNote,
  });

  final String icon;
  final Color color;
  final Color tileColor;
  final String label;
  final String value;
  final String note;

  /// Shown in bold before [note], for example "+0.6%".
  final String? boldNote;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 110),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: ProductColors.cardShadow,
              offset: Offset(0, 5),
              blurRadius: 18,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tileColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: SvgPicture.asset(icon),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: ProductText.statLabel),
                  const SizedBox(height: 3),
                  // Long figures shrink instead of breaking over two lines.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(value, style: ProductText.statValue),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        if (boldNote != null)
                          TextSpan(
                            text: '$boldNote ',
                            style: ProductText.statNoteBold,
                          ),
                        TextSpan(text: note),
                      ],
                    ),
                    style: ProductText.statNote,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
