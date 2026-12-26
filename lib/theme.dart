import 'package:material_ui/material_ui.dart';

/// Colours taken from the team's Figma palette (Pistachio, Butter, Lavender, Pink).
class SnColors {
  static const background = Color(0xFFF8F5ED);
  static const charcoal = Color(0xFF34372C);
  static const green = Color(0xFF94A473); // Pistachio, normal
  static const greenLight = Color(0xFFDEE3D4); // Pistachio, light :active
  static const butter = Color(0xFFDFCC92);
  static const butterLight = Color(0xFFF5EFDD);
  static const lavenderLight = Color(0xFFE7E1F2);
  static const pink = Color(0xFFCC98AA);
  static const pinkLight = Color(0xFFEFDFE5);
  static const white = Color(0xFFFFFFFF);
}

/// One helper for every text style, so sizes and weights stay the same as in Figma.
TextStyle snText(
  double size, {
  FontWeight weight = FontWeight.w400,
  double opacity = 1,
  Color color = SnColors.charcoal,
}) {
  return TextStyle(
    fontFamily: 'Inter', // bundled in assets/fonts, works offline
    fontSize: size,
    fontWeight: weight,
    color: color.withValues(alpha: opacity),
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: SnColors.green),
    scaffoldBackgroundColor: SnColors.background,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: SnColors.charcoal,
      displayColor: SnColors.charcoal,
    ),
  );
}
