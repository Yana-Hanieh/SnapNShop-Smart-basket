import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/app_state.dart';
import 'package:snapnshop/data/checkout.dart';
import 'package:snapnshop/data/sample_orders.dart';
import 'package:snapnshop/models/order.dart';

import 'package:snapnshop/screens/live_cart/live_cart_screen.dart';
import 'package:snapnshop/screens/shopping_list/shopping_list_screen.dart';
import 'package:snapnshop/screens/order_history/order_history_screen.dart';
import 'package:snapnshop/screens/checkout_summary/checkout_summary_screen.dart';
import 'package:snapnshop/screens/payment/payment_screen.dart';
import 'package:snapnshop/screens/receipt/receipt_screen.dart';
import 'package:snapnshop/screens/past_order_detail/past_order_detail_screen.dart';

import 'package:snapnshop/screens/home/home_shell.dart';
import 'package:snapnshop/screens/home_screen.dart';
import 'package:snapnshop/screens/preferences/shopping_profile_page.dart';
import 'package:snapnshop/screens/item_detail_screen.dart';
import 'package:snapnshop/screens/qr_scan_screen.dart';
import 'package:snapnshop/screens/splash_screen.dart';

void main() {
  runApp(const SnapNShopApp());
}

class SnapNShopApp extends StatelessWidget {
  const SnapNShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapNShop',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AppModeScreen(),
      // Named screens used by the Splash, Login, Home and QR screens.
      routes: {
        '/home': (_) => const MainNavigation(),
        '/scan': (_) => const QrScanScreen(),
        '/item': (_) => const ItemDetailScreen(),
      },
    );
  }
}

// Temporary entry screen to access both customer and retailer interfaces.
class AppModeScreen extends StatelessWidget {
  const AppModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'SnapNShop',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.charcoal),
                  ),
                  const SizedBox(height: 12),
                  const Text('Choose an interface', style: TextStyle(fontSize: 16, color: AppColors.muted)),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const SplashScreen()));
                      },
                      child: const Text('Customer App'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeShell()));
                      },
                      child: const Text('Store Dashboard'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Customer App after logging in: Home, Lists, Orders and Profile tabs.
///
/// It also carries the basket through the purchase: Live cart → Checkout
/// summary → Payment → Receipt, and adds the paid order to Order history.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  /// Past orders, newest first. A paid basket is added at the top.
  final List<Order> _orders = [...sampleOrders];

  /// Items added to the shopping list with "Shop this list again".
  final List<OrderItem> _listAdditions = [];

  void _onTabSelected(int index) {
    // Otherwise the keyboard stays open over the next tab.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentIndex = index);
  }

  /// Closes every screen opened on top of the tabs (cart, checkout, payment...).
  void _backToTabs() {
    Navigator.of(context).popUntil((route) => route.settings.name == '/home' || route.isFirst);
  }

  void _goToTab(int index) {
    _backToTabs();
    _onTabSelected(index);
  }

  /// "#07" for basket SNS-BASKET-07, or 7 when no basket is connected.
  int get _basketNo {
    final code = AppState.basketId.value;
    return int.tryParse(code?.split('-').last ?? '') ?? 7;
  }

  void _openLiveCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LiveCartScreen(
          onCheckout: (items) => _openCheckoutSummary(buildOrder(items, basketNo: _basketNo)),
          onNavigationTap: _goToTab,
        ),
      ),
    );
  }

  void _openCheckoutSummary(Order order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            CheckoutSummaryScreen(order: order, onPayWithCard: () => _openPayment(order), onNavigationTap: _goToTab),
      ),
    );
  }

  void _openPayment(Order order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          order: order,
          onPaid: (method) => _openReceipt(order.copyWith(paidWith: method, date: DateTime.now())),
        ),
      ),
    );
  }

  void _openReceipt(Order paid) {
    setState(() => _orders.insert(0, paid));
    // The basket is paid: it can't go back to Checkout or Payment.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => ReceiptScreen(order: paid, onDone: () => _goToTab(0), onViewItems: () => _openOrder(paid)),
      ),
      (route) => route.settings.name == '/home' || route.isFirst,
    );
  }

  void _openOrder(Order order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PastOrderDetailScreen(order: order, onShopAgain: order.items.isEmpty ? null : () => _shopAgain(order)),
      ),
    );
  }

  void _shopAgain(Order order) {
    setState(() => _listAdditions.addAll(order.items));
    _goToTab(1);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Added the ${order.itemCount} items to your shopping list')));
  }

  @override
  Widget build(BuildContext context) {
    // IndexedStack keeps every tab alive, so lists and filters are not lost.
    final tabs = <Widget>[
      HomeScreen(
        onViewCart: _openLiveCart,
        onNavigationTap: _onTabSelected,
        onOpenPreferences: () => _onTabSelected(3),
      ),
      ShoppingListScreen(
        // A new key rebuilds the list when items are added to it.
        key: ValueKey(_listAdditions.length),
        onNavigationTap: _onTabSelected,
        extraItems: List.of(_listAdditions),
      ),
      OrderHistoryScreen(orders: List.of(_orders), onTabSelected: _onTabSelected, onOrderTap: _openOrder),
      ShoppingProfilePage(onNavigationTap: _onTabSelected),
    ];
    return IndexedStack(
      index: _currentIndex,
      children: [
        // Only the visible tab takes part in page animations (snack bars, heroes).
        for (var i = 0; i < tabs.length; i++) HeroMode(enabled: i == _currentIndex, child: tabs[i]),
      ],
    );
  }
}
