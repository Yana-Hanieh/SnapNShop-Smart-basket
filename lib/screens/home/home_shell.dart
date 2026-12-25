import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/widgets/app_tab_bar.dart';
import 'package:snapnshop/data/sample_activity.dart';
import 'package:snapnshop/data/sample_devices.dart';
import 'package:snapnshop/data/sample_product_stats.dart';
import 'package:snapnshop/data/sample_products.dart';
import 'package:snapnshop/data/sample_sales.dart';
import 'package:snapnshop/screens/basket_activity/basket_activity_screen.dart';
import 'package:snapnshop/screens/basket_settings/basket_settings_screen.dart';
import 'package:snapnshop/screens/product_management/product_management_screen.dart';
import 'package:snapnshop/screens/sales/sales_screen.dart';

/// The store's main screens, with the bottom tab bar to move between them.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _tabs = <AppTab>[
    (label: 'Sales', icon: 'assets/icons/receipt.svg'),
    (label: 'Products', icon: 'assets/icons/box_dark.svg'),
    (label: 'Activity', icon: 'assets/icons/focus.svg'),
    (label: 'Settings', icon: 'assets/icons/sliders.svg'),
  ];

  /// The app opens on Products.
  int _index = 1;

  void _select(int index) {
    // Otherwise the keyboard stays open over the next screen.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keeps every screen alive, so filters and scrolling are not lost.
      body: IndexedStack(
        index: _index,
        children: const [
          SalesScreen(
            periods: sampleSalesPeriods,
            transactions: sampleTransactions,
          ),
          ProductManagementScreen(
            stats: sampleProductStats,
            products: sampleProducts,
            categories: sampleProductCategories,
          ),
          BasketActivityScreen(
            events: sampleBasketEvents,
            summary: sampleNetworkSummary,
          ),
          BasketSettingsScreen(devices: sampleDevices),
        ],
      ),
      bottomNavigationBar: AppTabBar(
        tabs: _tabs,
        selected: _index,
        onSelected: _select,
      ),
    );
  }
}
