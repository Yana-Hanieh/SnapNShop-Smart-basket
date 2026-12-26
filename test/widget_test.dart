
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/data/sample_orders.dart';
import 'package:snapnshop/main.dart';
import 'package:snapnshop/screens/order_history/order_history_screen.dart';
import 'package:snapnshop/screens/past_order_detail/past_order_detail_screen.dart';

Future<void> phone(WidgetTester tester) =>
    tester.binding.setSurfaceSize(const Size(390, 844));

Widget wrap(Widget screen) => MaterialApp(
      theme: ThemeData(fontFamily: 'Inter'),
      home: screen,
    );

Future<void> openCustomerApp(WidgetTester tester) async {
  await tester.pumpWidget(const SnapNShopApp());
  await tester.tap(find.text('Customer App'));
  await tester.pumpAndSettle();
}

Future<void> openStoreDashboard(WidgetTester tester) async {
  await tester.pumpWidget(const SnapNShopApp());
  await tester.tap(find.text('Store Dashboard'));
  await tester.pumpAndSettle();
}

Future<void> proceedToPayment(WidgetTester tester) async {
  await tester.tap(find.text('Checkout'));
  await tester.pumpAndSettle();

  expect(find.text('Payment Method'), findsOneWidget);

  await tester.tap(find.text('Pay with card'));
  await tester.pumpAndSettle();

  expect(find.text('PAYMENT METHOD'), findsOneWidget);
}

void main() {
  test('Money is shown in lira with commas', () {
    expect(lira(1248.3), '₺1,248.30');
    expect(lira(-12), '−₺12.00');
    expect(liraShort(49), '₺49');
  });

  test('Sample basket adds up to the total on the receipt', () {
    final sum = latestOrder.items.fold(0.0, (s, i) => s + i.lineTotal);
    expect(sum, closeTo(latestOrder.subtotal, 0.001));
    expect(latestOrder.items.length, latestOrder.itemCount);
  });

  testWidgets('Store Dashboard opens with four products', (tester) async {
    await openStoreDashboard(tester);
    expect(find.text('4 products'), findsOneWidget);
  });

  testWidgets('Pay, see the receipt, then open all items', (tester) async {
    await phone(tester);
    await openCustomerApp(tester);

    await proceedToPayment(tester);

    await tester.tap(find.text('Pay now'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text('₺486.75'), findsOneWidget);
    expect(find.text('You saved ₺12.00 today'), findsOneWidget);

    await tester.tap(find.text('View all 14 items'));
    await tester.pumpAndSettle();

    expect(find.text('Order #SNS-240871'), findsOneWidget);
    expect(find.text('DAIRY & EGGS'), findsOneWidget);
  });

  testWidgets('Receipt "Back to home" opens Order history', (tester) async {
    await phone(tester);
    await openCustomerApp(tester);

    await proceedToPayment(tester);

    await tester.tap(find.text('Pay now'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();

    expect(find.text('My orders'), findsOneWidget);
  });

  testWidgets('Order history groups by month, filters and searches',
      (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      wrap(
        OrderHistoryScreen(
          orders: sampleOrders,
          now: DateTime(2026, 12, 21),
        ),
      ),
    );

    expect(find.text('DECEMBER 2026'), findsOneWidget);
    expect(find.text('NOVEMBER 2026'), findsOneWidget);
    expect(find.text('₺1,248.30'), findsOneWidget);
    expect(find.text('₺49 over'), findsOneWidget);

    await tester.ensureVisible(find.text('Over budget'));
    await tester.tap(find.text('Over budget'));
    await tester.pumpAndSettle();

    expect(find.text('2 Dec · 10:05'), findsOneWidget);
    expect(find.text('12 Dec · 12:14'), findsNothing);

    await tester.ensureVisible(find.text('All'));
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'croissant');
    await tester.pumpAndSettle();

    expect(find.text('12 Dec · 12:14'), findsOneWidget);
    expect(find.text('8 Dec · 18:40'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pumpAndSettle();

    expect(find.text('No orders found'), findsOneWidget);
  });

  testWidgets('Past order detail lists every item and the bill',
      (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      wrap(PastOrderDetailScreen(order: latestOrder)),
    );

    expect(find.text('Whole milk 1L'), findsOneWidget);
    expect(find.text('2 × ₺24.95'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Paid with'), 300);

    expect(find.text('−₺12.00'), findsOneWidget);
    expect(find.text('Visa •••• 4821'), findsWidgets);
  });
}
