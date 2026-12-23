import 'package:material_ui/material_ui.dart';

import '../sales_style.dart';

/// White rounded card that holds one section of the screen.
class SalesCard extends StatelessWidget {
  const SalesCard({super.key, required this.children, this.bottomPadding = 20});

  final List<Widget> children;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPadding),
      decoration: BoxDecoration(
        color: SalesColors.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Small rounded label. It is a button when [onPressed] is set.
class SalesPill extends StatelessWidget {
  const SalesPill({
    super.key,
    required this.label,
    required this.color,
    required this.style,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    this.radius = 14,
    this.onPressed,
  });

  final String label;
  final Color color;
  final TextStyle style;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Padding(
      padding: padding,
      child: Text(label, style: style),
    );
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: onPressed == null
          ? text
          : Semantics(
              button: true,
              child: InkWell(onTap: onPressed, child: text),
            ),
    );
  }
}

/// Coloured round dot in front of a label.
class SalesDot extends StatelessWidget {
  const SalesDot({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// A row of the product and transaction lists: coloured square, name and
/// details on the left, amount and pill on the right.
class SalesListRow extends StatelessWidget {
  const SalesListRow({
    super.key,
    required this.squareColor,
    required this.squareRadius,
    required this.gap,
    required this.name,
    required this.nameStyle,
    required this.details,
    required this.amount,
    required this.amountStyle,
    required this.pillGap,
    required this.pill,
  });

  final Color squareColor;
  final double squareRadius;

  /// Between the square and the name.
  final double gap;
  final String name;
  final TextStyle nameStyle;
  final String details;
  final String amount;
  final TextStyle amountStyle;

  /// Between the amount and the pill.
  final double pillGap;
  final Widget pill;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: squareColor,
                borderRadius: BorderRadius.circular(squareRadius),
              ),
            ),
            SizedBox(width: gap),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: nameStyle),
                  const SizedBox(height: 4),
                  Text(details, style: SalesText.details),
                ],
              ),
            ),
            const SizedBox(width: 9),
            // Large text shrinks here, so the name keeps most of the row.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(amount, style: amountStyle),
                  ),
                  SizedBox(height: pillGap),
                  FittedBox(fit: BoxFit.scaleDown, child: pill),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
