
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/data/sample_orders.dart';

import 'package:snapnshop/screens/live_cart/live_cart_screen.dart';
import 'package:snapnshop/screens/shopping_list/shopping_list_screen.dart';
import 'package:snapnshop/screens/order_history/order_history_screen.dart';
import 'package:snapnshop/screens/checkout_summary/checkout_summary_screen.dart';
import 'package:snapnshop/screens/payment/payment_screen.dart';
import 'package:snapnshop/screens/receipt/receipt_screen.dart';
import 'package:snapnshop/screens/past_order_detail/past_order_detail_screen.dart';

import 'package:snapnshop/screens/home/home_shell.dart';
import 'package:snapnshop/screens/home_screen.dart';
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
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose an interface',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SplashScreen(),
                          ),
                        );
                      },
                      child: const Text('Customer App'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HomeShell(),
                          ),
                        );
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

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    if (index == 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile is coming soon.')),
      );
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  /// Closes every screen opened on top of the tabs (cart, checkout, payment...).
  void _backToTabs() {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == '/home' || route.isFirst,
    );
  }

  void _openLiveCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LiveCartScreen(
          onCheckout: _openCheckoutSummary,
          onNavigationTap: (index) {
            _backToTabs();
            _onTabSelected(index);
          },
        ),
      ),
    );
  }

  void _openCheckoutSummary() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutSummaryScreen(
          onPayWithCard: _openPayment,
          onNavigationTap: (index) {
            _backToTabs();
            _onTabSelected(index);
          },
        ),
      ),
    );
  }

  void _openPayment() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentScreen(onPaid: _openReceipt),
      ),
    );
  }

  void _openReceipt() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReceiptScreen(
          order: latestOrder,
          onDone: _backToTabs,
          onViewItems: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PastOrderDetailScreen(order: latestOrder),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentIndex) {
      case 1:
        return ShoppingListScreen(onNavigationTap: _onTabSelected);

      case 2:
        return OrderHistoryScreen(
          orders: sampleOrders,
          onTabSelected: _onTabSelected,
          onOrderTap: (order) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PastOrderDetailScreen(order: order),
              ),
            );
          },
        );

      case 0:
      default:
        return HomeScreen(
          onViewCart: _openLiveCart,
          onNavigationTap: _onTabSelected,
        );
    }
  }
}
