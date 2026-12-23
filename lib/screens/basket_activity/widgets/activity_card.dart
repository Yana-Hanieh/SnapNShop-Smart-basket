import 'package:material_ui/material_ui.dart';

import '../../basket_settings/basket_settings_style.dart' show hairline;
import '../basket_activity_style.dart';

/// White rounded card that holds one section of the screen.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.children,
  });

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ActivityColors.card,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: ActivityColors.cardBorder, width: hairline),
        boxShadow: const [
          BoxShadow(
            color: ActivityColors.cardShadow,
            offset: Offset(0, 7),
            blurRadius: 24,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Thin line under a row of a card.
BoxDecoration bottomLine([Color color = ActivityColors.divider]) =>
    BoxDecoration(
      border: Border(
        bottom: BorderSide(color: color, width: hairline),
      ),
    );
