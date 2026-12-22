import 'package:material_ui/material_ui.dart';

import '../basket_settings/basket_settings_style.dart' show settingsText;
import '../product_management/product_management_format.dart';

/// Colours that only the Sales design uses.
/// The brand colours (sage, butter, ...) come from AppColors.
abstract final class SalesColors {
  static const page = Color(0xFFF5F5ED);
  static const card = Color(0xFFFFFEFA);
  static const ink = Color(0xFF2F382F);
  static const muted = Color(0xFF62695F);
  static const caption = Color(0xFF636B60);
  static const revenueLabel = Color(0xFF3F513D);
  static const liveFeedText = Color(0xFF696174);

  static const buttonShadow = Color(0x0D363850);
  static const revenueShadow = Color(0x33B5A9DF);
  static const line = Color(0xFFE3DCED);

  static const softLavender = Color(0xFFF0EBF0);
  static const selectionCard = Color(0xFFE7E1F2);
  static const selectedBar = Color(0xFFB09ACB);
  static const seeAllButton = Color(0xFFE1E9D9);
  static const productTile = Color(0xFFF4F5EE);
  static const rankPill = Color(0xFFD8E5CC);
}

/// Text styles of the screen, all in Inter.
abstract final class SalesText {
  static final caption = settingsText(
    9,
    13.5,
    SalesColors.caption,
    weight: FontWeight.w600,
  );
  static final title = _bold(21, 23.1, letterSpacing: -0.8);
  static final heading = _bold(14, 21, letterSpacing: -0.35);
  static final note = settingsText(10, 15, SalesColors.muted);

  static final revenueLabel = settingsText(
    11,
    16.5,
    SalesColors.revenueLabel,
    weight: FontWeight.w700,
    letterSpacing: 0.4,
  );
  static final revenue = _bold(34, 34, letterSpacing: -1.8);
  static final statLabel = settingsText(
    10.5,
    15.75,
    SalesColors.muted,
    weight: FontWeight.w600,
  );
  static final statValue = _bold(18, 27);

  static final toggle = settingsText(
    9.5,
    14.25,
    SalesColors.ink,
    weight: FontWeight.w600,
  );

  /// Period button and selected bar.
  static final label = _bold(10.5, 15.75);

  /// Chart labels, buttons and product revenue.
  static final strong = _bold(11, 16.5);
  static final productName = _bold(10.5, 13.125);
  static final details = settingsText(10.5, 15.75, SalesColors.muted);
  static final transaction = _bold(12, 18);
  static final pill = _bold(9, 13.5);

  static TextStyle _bold(
    double size,
    double lineHeight, {
    double letterSpacing = 0,
  }) => settingsText(
    size,
    lineHeight,
    SalesColors.ink,
    weight: FontWeight.w700,
    letterSpacing: letterSpacing,
  );
}

/// Writes 14820.5 as "$14,820.50".
String money(double amount) {
  final [dollars, cents] = amount.toStringAsFixed(2).split('.');
  return '\$${grouped(int.parse(dollars))}.$cents';
}
