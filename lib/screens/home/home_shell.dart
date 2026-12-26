import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/widgets/app_tab_bar.dart';
import 'package:snapnshop/data/sample_activity.dart';
import 'package:snapnshop/data/sample_devices.dart';
import 'package:snapnshop/data/sample_product_stats.dart';
import 'package:snapnshop/data/sample_products.dart';
import 'package:snapnshop/data/sample_sales.dart';
import 'package:snapnshop/models/basket_device.dart';
import 'package:snapnshop/screens/basket_activity/basket_activity_screen.dart';
import 'package:snapnshop/screens/basket_settings/basket_settings_screen.dart';
import 'package:snapnshop/screens/product_management/product_management_screen.dart';
import 'package:snapnshop/screens/sales/sales_screen.dart';

import 'store_actions.dart';

/// The store's main screens (the customer's shopping profile lives in the
/// Customer App's Profile tab), with the bottom tab bar to move between them.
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

  /// Baskets of the store; the manager can add, restart and remove them.
  final List<BasketDevice> _devices = [...sampleDevices];

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _notifications() => showStoreNotifications(context, sampleBasketEvents);

  Future<void> _addDevice() async {
    final added = await showAddDeviceDialog(context, {for (final d in _devices) d.id});
    if (added == null || !mounted) return;
    setState(() => _devices.add(added));
    _message('${added.id} added');
  }

  Future<void> _deviceOptions(BasketDevice device) async {
    final action = await showDeviceOptions(context, device);
    if (action == null || !mounted) return;
    switch (action) {
      case DeviceAction.restart:
        _message('Restarting ${device.id}…');
      case DeviceAction.remove:
        setState(() => _devices.remove(device));
        _message('${device.id} removed');
    }
  }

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
        children: [
          for (final (i, tab) in <Widget>[
            SalesScreen(periods: sampleSalesPeriods, transactions: sampleTransactions, onNotifications: _notifications),
            const ProductManagementScreen(
              stats: sampleProductStats,
              products: sampleProducts,
              categories: sampleProductCategories,
            ),
            BasketActivityScreen(
              events: sampleBasketEvents,
              summary: sampleNetworkSummary,
              onNotifications: _notifications,
              onRefresh: () => _message('Basket network is up to date'),
            ),
            BasketSettingsScreen(
              devices: List.of(_devices),
              onNotifications: _notifications,
              onRefresh: () => _message('All baskets checked just now'),
              onAddDevice: _addDevice,
              onDeviceOptions: _deviceOptions,
            ),
          ].indexed)
            // Only the visible tab takes part in page animations (snack bars).
            HeroMode(enabled: i == _index, child: tab),
        ],
      ),
      bottomNavigationBar: AppTabBar(tabs: _tabs, selected: _index, onSelected: _select),
    );
  }
}
