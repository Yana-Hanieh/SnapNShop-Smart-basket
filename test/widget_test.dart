
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/app_state.dart';

import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/utils/receipt_export.dart';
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

/// Loads the real Inter font, so text in tests is measured like on a phone.
Future<void> loadInter() async {
  final loader = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await loader.load();
}

/// Customer App: splash, log in, then Home.
Future<void> logInToCustomerApp(WidgetTester tester) async {
  await tester.pumpWidget(const SnapNShopApp());
  await tester.tap(find.text('Customer App'));

  // The splash plays its animation, then moves on to Login by itself.
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  expect(find.text('Welcome'), findsOneWidget);

  await tester.enterText(find.byType(TextField).at(0), 'razan@mail.com');
  await tester.enterText(find.byType(TextField).at(1), 'secret123');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
  await tester.pumpAndSettle();
}

/// Logs in with a basket already connected and opens the Live cart.
Future<void> openCustomerApp(WidgetTester tester) async {
  AppState.basketId.value = 'SNS-BASKET-07';
  await logInToCustomerApp(tester);
  await tester.tap(find.text('View live cart'));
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
  setUpAll(loadInter);
  tearDown(() => AppState.basketId.value = null);

  testWidgets('Customer App goes from splash and login to Home', (tester) async {
    await phone(tester);
    await logInToCustomerApp(tester);
    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('Scan QR code'), findsOneWidget);
  });

  testWidgets('Profile tab and Home preference cards open My Shopping Profile', (tester) async {
    await phone(tester);
    await logInToCustomerApp(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Shopping Profile'), findsOneWidget);
    expect(find.textContaining('coming soon'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('My Shopping Profile'), findsOneWidget);
    expect(find.textContaining('built by a teammate'), findsNothing);
  });

  testWidgets('The PDF receipt can be made, with lira signs', (tester) async {
    final bytes = await tester.runAsync(() => buildReceiptPdf(latestOrder));
    expect(bytes, isNotNull);
    expect(String.fromCharCodes(bytes!.take(4)), '%PDF');
    expect(receiptText(latestOrder), contains('Total paid  ₺486.75'));
  });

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

  testWidgets('The cart total follows through Checkout, Payment and Receipt', (tester) async {
    await phone(tester);
    await openCustomerApp(tester);

    // Live cart demo: 4 products × 2 = ₺350.00, FRESH10 takes ₺12.00 off.
    expect(find.text('₺350.00'), findsOneWidget);
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('₺350.00'), findsOneWidget);
    expect(find.text('₺338.00'), findsOneWidget);

    await tester.tap(find.text('Pay with card'));
    await tester.pumpAndSettle();
    expect(find.text('PAYMENT METHOD'), findsOneWidget);
    expect(find.text('₺338.00'), findsWidgets);

    await tester.tap(find.text('Pay now'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text('₺338.00'), findsOneWidget);
    expect(find.text('You saved ₺12.00 today'), findsOneWidget);

    await tester.tap(find.text('View all 4 items'));
    await tester.pumpAndSettle();
    expect(find.text('Organic Bananas'), findsOneWidget);
    expect(find.text('2 × ₺40.00'), findsOneWidget);
  });

  testWidgets('A paid basket shows up first in Order history', (tester) async {
    await phone(tester);
    await openCustomerApp(tester);
    await proceedToPayment(tester);
    await tester.tap(find.text('Pay now'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    expect(find.text('Good morning!'), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('My orders'), findsOneWidget);
    expect(find.text('₺338.00'), findsOneWidget);
  });

  testWidgets('Shop this list again adds the items to the shopping list', (tester) async {
    await phone(tester);
    await logInToCustomerApp(tester);
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12 Dec · 12:14'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Shop this list again'));
    await tester.pumpAndSettle();
    expect(find.text('Added the 14 items to your shopping list'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sourdough bread'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Sourdough bread'), findsOneWidget);
  });

  testWidgets('Lists keep their items when switching tabs', (tester) async {
    await phone(tester);
    await logInToCustomerApp(tester);
    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    final before = find.byType(Checkbox).evaluate().length;
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox).evaluate().length, before);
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
