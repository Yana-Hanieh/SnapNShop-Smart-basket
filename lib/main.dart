import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/sample_orders.dart';
import 'models/order.dart';
import 'screens/order_history/order_history_screen.dart';
import 'screens/past_order_detail/past_order_detail_screen.dart';
import 'screens/payment/payment_screen.dart';
import 'screens/receipt/receipt_screen.dart';

void main() => runApp(const SnapNShopApp());

/// Screen names used to move between screens.
abstract final class Routes {
  static const payment = '/';
  static const receipt = '/receipt';
  static const orders = '/orders';
  static const orderDetail = '/order';
}

/// The SnapNShop app.
///
/// Each teammate adds their screens under `lib/screens/<screen_name>/`.
/// Shared colours, fonts and widgets live in `lib/core/`.
///
/// For now the app starts on Payment so the after-purchase flow can be tried:
/// Payment → Receipt → (View all items) Past order detail,
/// Receipt → (Back to home) Order history → tap an order → Past order detail.
class SnapNShopApp extends StatelessWidget {
  const SnapNShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapNShop',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: Routes.payment,
      routes: {
        Routes.payment: (context) =>
            PaymentScreen(onPaid: () => Navigator.pushReplacementNamed(context, Routes.receipt)),
        Routes.receipt: (context) => ReceiptScreen(
          order: latestOrder,
          onViewItems: () => Navigator.pushNamed(context, Routes.orderDetail, arguments: latestOrder),
          // Until the Home screen exists, "Back to home" goes to Order history.
          onDone: () => Navigator.pushNamedAndRemoveUntil(context, Routes.orders, (_) => false),
        ),
        Routes.orders: (context) => OrderHistoryScreen(
          orders: sampleOrders,
          onOrderTap: (order) => Navigator.pushNamed(context, Routes.orderDetail, arguments: order),
        ),
        Routes.orderDetail: (context) =>
            PastOrderDetailScreen(order: ModalRoute.of(context)!.settings.arguments as Order? ?? latestOrder),
      },
    );
  }
}
