
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/data/sample_orders.dart';
import 'package:snapnshop/screens/live_order/live_order_screen.dart';
import 'package:snapnshop/screens/order_history/order_history_screen.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8A9B79),
        ),
        useMaterial3: true,
      ),
      home: const MainNavigation(),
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
    if (index == 1 || index == 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            index == 1
                ? 'Shopping List is coming soon.'
                : 'Profile is coming soon.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentIndex) {
      case 2:
        return OrderHistoryScreen(
          orders: sampleOrders,
          onTabSelected: _onTabSelected,
        );

      case 0:
      default:
        return LiveCartScreen(
          onNavigationTap: _onTabSelected,
        );
    }
  }
}
