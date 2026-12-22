import 'package:material_ui/material_ui.dart';

/// Colours that only the Basket settings design uses.
/// The brand colours (sage, butter, ...) come from AppColors.
abstract final class SettingsColors {
  static const statusBar = Color(0xFFEFEFE6);
  static const page = Color(0xFFEDEDE4);
  static const section = Color(0xFFF1F1E8);
  static const card = Color(0xFFFFFEF8);
  static const cardBorder = Color(0xFFCED8C6);
  static const cardShadow = Color(0x0517231F);
  static const divider = Color(0xFFE5EBE8);
  static const rowDivider = Color(0xFFEDF0EF);

  static const ink = Color(0xFF22232F);
  static const muted = Color(0xFF66725F);

  static const refreshText = Color(0xFF405049);
  static const refreshBorder = Color(0xFFDCE3E0);
  static const addText = Color(0xFF493B61);
  static const addBorder = Color(0xFFC4B2DE);

  static const onlineText = Color(0xFF496044);
  static const attentionText = Color(0xFF756023);
  static const offlineText = Color(0xFF76618F);
  static const offlinePill = Color(0xFFD8C8EE);
}

/// Thin border width used throughout the design.
const hairline = 0.635;

/// Inter text with the line height given in pixels, as Figma does.
TextStyle settingsText(
  double size,
  double lineHeight,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double letterSpacing = 0,
}) => TextStyle(
  fontSize: size,
  height: lineHeight / size,
  leadingDistribution: TextLeadingDistribution.even,
  fontWeight: weight,
  letterSpacing: letterSpacing,
  color: color,
);
