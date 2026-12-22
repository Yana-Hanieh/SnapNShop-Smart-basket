import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/sample_product_stats.dart';
import 'data/sample_products.dart';
import 'screens/product_management/product_management_screen.dart';

void main() => runApp(const SnapNShopApp());

/// The SnapNShop app.
///
/// Each teammate adds their screens under `lib/screens/<screen_name>/`.
/// Shared colours, fonts and widgets live in `lib/core/`.
class SnapNShopApp extends StatelessWidget {
  const SnapNShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapNShop',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const ProductManagementScreen(
        stats: sampleProductStats,
        products: sampleProducts,
      ),
    );
  }
}
