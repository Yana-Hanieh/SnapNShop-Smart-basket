import 'package:material_ui/material_ui.dart';

/// DM Sans text with the line height given in pixels, as Figma does.
/// It is a variable font, so the weight is also set through fontVariations.
TextStyle dmSans(
  double size,
  double lineHeight,
  Color color, {
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontFamily: 'DM Sans',
  fontSize: size,
  height: lineHeight / size,
  leadingDistribution: TextLeadingDistribution.even,
  fontWeight: weight,
  fontVariations: [
    const FontVariation('opsz', 14),
    FontVariation('wght', weight.value.toDouble()),
  ],
  letterSpacing: 0,
  color: color,
);
