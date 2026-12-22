import 'package:material_ui/material_ui.dart';

/// Colours that only the Product management design uses.
/// The brand colours (sage, butter, ...) come from AppColors.
abstract final class ProductColors {
  static const page = Color(0xFFF2F2E9);
  static const card = Color(0xFFFFFEF8);
  static const ink = Color(0xFF30392F);
  static const muted = Color(0xFF5D6858);
  static const cardShadow = Color(0x0864735D);
  static const productShadow = Color(0x0A64735D);

  // Icon tiles on the stat cards
  static const butterTile = Color(0xFFFBF2DD);
  static const greenTile = Color(0xFFDCE6D3);
  static const lavenderTile = Color(0xFFE7DDF0);

  // Search and filters
  static const searchBorder = Color(0xFFE4E4EF);
  static const filterButton = Color(0xFF40573F);
  static const selectedRing = Color(0xFF64735D);

  // Product cards
  static const editButton = Color(0xFFF0EBF0);
  static const divider = Color(0xFFE8E8EF);
  static const lowStockPill = Color(0xFFFBF2DD);
  static const outOfStockPill = Color(0xFFE5DBEF);
  static const inStockDot = Color(0xFF596245);
  static const lowStockDot = Color(0xFF8D7628);
  static const outOfStockDot = Color(0xFF80639A);
}

/// Text styles of the screen. DM Sans and Manrope are variable fonts, so the
/// weight is also set through fontVariations.
abstract final class ProductText {
  // Stat cards
  static final statLabel = _dmSans(9, 13.5, FontWeight.w400);
  static final statNote = _dmSans(8, 12, FontWeight.w400);
  static final statNoteBold = _dmSans(8, 12, FontWeight.w700);
  static final statValue = _manrope(19, 26, FontWeight.w800);

  // Search, filters and list heading
  static final search = _dmSans(12, 16, FontWeight.w400);
  static final chip = _dmSans(10, 15, FontWeight.w700);
  static final listHeading = _dmSans(9, 13.5, FontWeight.w600);

  // Product cards
  static final sku = _dmSans(10, 15, FontWeight.w700);
  static final category = _dmSans(9, 13.5, FontWeight.w400);
  static final name = _manrope(14, 19, FontWeight.w400, letterSpacing: -0.56);
  static final price = _manrope(14, 19, FontWeight.w800);
  static final stock = _dmSans(10, 15, FontWeight.w700);
  static final quantity = _dmSans(10, 15, FontWeight.w900);
  static final accuracy = _manrope(
    10,
    14,
    FontWeight.w800,
    color: ProductColors.muted,
  );

  static TextStyle _dmSans(double size, double lineHeight, FontWeight weight) =>
      TextStyle(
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
        color: ProductColors.muted,
      );

  static TextStyle _manrope(
    double size,
    double lineHeight,
    FontWeight weight, {
    double letterSpacing = 0,
    Color color = ProductColors.ink,
  }) => TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    height: lineHeight / size,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    letterSpacing: letterSpacing,
    color: color,
  );
}
