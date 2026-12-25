import 'package:material_ui/material_ui.dart';

import '../basket_settings/basket_settings_style.dart' show settingsText;

/// Colours that only the Preferences design uses.
abstract final class PreferencesColors {
  static const page = Color(0xFFF5F5EE);
  static const card = Color(0xFFFEFEFB);
  static const cardShadow = Color(0x0F2E362E);
  static const panel = Color(0xFFF4F5EF);
  static const chip = Color(0xFFEFEBF0);
  static const divider = Color(0xFFE9EAE2);
  static const selectedBorder = Color(0xFF6B775F);

  static const ink = Color(0xFF2F362D);
  static const muted = Color(0xFF5C6456);
  static const placeholder = Color(0xFF696F63);

  static const alert = Color(0xFFF3D78B);
  static const diet = Color(0xFFDAE3C5);
  static const brand = Color(0xFFC4B3D0);
  static const budgetValue = Color(0xFFE6E1F1);

  /// Switches and slider thumbs.
  static const control = Color(0xFF465641);
  static const switchOff = Color(0xFFC9C8C6);
  static const thumbShadow = Color(0x331F1F2B);
}

/// Text styles of the screen, all in Inter.
abstract final class PreferencesText {
  static final title = _bold(20, 26, letterSpacing: -0.4);
  static final cardTitle = _bold(14, 18, letterSpacing: -0.14);
  static final value = _bold(18, 22);
  static final section = _bold(
    10,
    13,
    color: PreferencesColors.muted,
    letterSpacing: 0.4,
  );

  static final body = settingsText(12, 16, PreferencesColors.muted);
  static final small = settingsText(11, 15, PreferencesColors.muted);
  static final field = settingsText(12, 16, PreferencesColors.ink);
  static final fieldHint = settingsText(12, 16, PreferencesColors.placeholder);

  static final control = _semiBold(12, 16);
  static final chip = _semiBold(11, 14);
  static final label = _semiBold(11, 14, color: PreferencesColors.muted);

  static TextStyle _bold(
    double size,
    double lineHeight, {
    Color color = PreferencesColors.ink,
    double letterSpacing = 0,
  }) => settingsText(
    size,
    lineHeight,
    color,
    weight: FontWeight.w700,
    letterSpacing: letterSpacing,
  );

  static TextStyle _semiBold(
    double size,
    double lineHeight, {
    Color color = PreferencesColors.ink,
  }) => settingsText(size, lineHeight, color, weight: FontWeight.w600);
}
