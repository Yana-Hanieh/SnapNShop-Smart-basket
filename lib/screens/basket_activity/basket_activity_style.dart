import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/dm_sans.dart';

import '../basket_settings/basket_settings_style.dart' show settingsText;

/// Colours that only the Basket activity design uses.
/// The brand colours (sage, butter, ...) come from AppColors.
abstract final class ActivityColors {
  static const page = Color(0xFFF1F1E8);
  static const card = Color(0xFFFFFEFA);
  static const cardBorder = Color(0xFFCCD5C5);
  static const cardShadow = Color(0x0A2F3040);
  static const headerDivider = Color(0xFFE3E6DB);
  static const divider = Color(0xFFE5E7DD);

  static const heading = Color(0xFF303D2B);
  static const ink = Color(0xFF35432E);
  static const muted = Color(0xFF697260);
  static const time = Color(0xFF6E7368);
  static const attention = Color(0xFF80651E);

  static const badge = Color(0xFF80639E);
  static const filter = Color(0xFFF0EBF0);
  static const filterText = Color(0xFF515E48);
  static const refreshBorder = Color(0xFFC8CDBE);
  static const refreshText = Color(0xFF4E6344);
}

/// Text styles of the screen: Inter for headings, DM Sans for the rest.
abstract final class ActivityText {
  static final title = settingsText(
    22,
    33,
    ActivityColors.heading,
    weight: FontWeight.w700,
    letterSpacing: -0.88,
  );
  static final heading = settingsText(
    16,
    24,
    ActivityColors.heading,
    letterSpacing: -0.64,
  );
  static final note = dmSans(10, 15, ActivityColors.muted);
  static final filter = dmSans(10, 13, ActivityColors.filterText);

  static final event = dmSans(
    10,
    15,
    ActivityColors.ink,
    weight: FontWeight.w700,
  );
  static final details = dmSans(8, 12, ActivityColors.muted);
  static final time = dmSans(8, 12, ActivityColors.time);

  static final summaryLabel = dmSans(9, 13.5, ActivityColors.muted);
  static final summaryValue = dmSans(
    9,
    13.5,
    ActivityColors.ink,
    weight: FontWeight.w800,
  );
  static final button = dmSans(
    10,
    15,
    ActivityColors.refreshText,
    weight: FontWeight.w700,
  );
}
