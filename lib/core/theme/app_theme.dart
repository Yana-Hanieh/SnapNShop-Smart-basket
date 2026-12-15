import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// App-wide theme. Inter is bundled in assets/fonts (see pubspec.yaml),
/// so it works offline and needs no extra package.
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.pistachio,
      primary: AppColors.pistachio,
      onPrimary: AppColors.charcoal,
      secondary: AppColors.lavender,
      surface: AppColors.white,
      onSurface: AppColors.charcoal,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.charcoal,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
    ),
  );
}
