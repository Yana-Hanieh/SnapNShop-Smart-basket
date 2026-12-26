import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/data/sample_product_stats.dart';
import 'package:snapnshop/data/sample_products.dart';
import 'package:snapnshop/main.dart';
import 'package:snapnshop/models/product.dart';
import 'package:snapnshop/screens/product_management/product_management_screen.dart';
import 'package:snapnshop/screens/product_management/widgets/product_card.dart';

Finder _field(String hint) => find.widgetWithText(TextFormField, hint);

Future<void> _open(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const SnapNShopApp());
  await tester.ensureVisible(find.text('Store Dashboard'));
  await tester.tap(find.text('Store Dashboard'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add Product'));
  await tester.pumpAndSettle();
}

Future<void> _openEdit(WidgetTester tester, String name) async {
  await tester.binding.setSurfaceSize(const Size(440, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const SnapNShopApp());
  await tester.ensureVisible(find.text('Store Dashboard'));
  await tester.tap(find.text('Store Dashboard'));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Edit $name'));
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, {String sku = 'pst-105'}) async {
  await tester.enterText(_field('Enter product name'), 'Orange Juice');
  await tester.enterText(_field('e.g. PST-105'), sku);
  await tester.enterText(_field('0.00'), '3,5');
  await tester.enterText(_field('0'), '12');
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Beverages').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Adds a product to the list and the figures', (tester) async {
    await _open(tester, const Size(440, 1400));
    await _fill(tester);
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();

    expect(find.text('Save Product'), findsNothing);
    expect(find.text('Orange Juice added'), findsOneWidget);
    expect(find.text('5 products'), findsOneWidget);
    // Total products 4 to 5, low stock 2 to 3.
    expect(find.text('5'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    final product = tester
        .widget<ProductCard>(find.byType(ProductCard).first)
        .product;
    expect(product.sku, 'PST-105');
    expect(product.category, 'Beverages');
    expect(product.price, 3.5);
    expect(product.status, StockStatus.lowStock);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('Does not save missing values or a used SKU', (tester) async {
    await _open(tester, const Size(440, 1400));
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();
    for (final error in [
      'Enter a name',
      'Enter a SKU',
      'Choose a category',
      'Enter a price',
      'Enter a quantity',
    ]) {
      expect(find.text(error), findsOneWidget, reason: error);
    }

    await _fill(tester, sku: 'pst-101');
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();
    expect(find.text('Already in use'), findsOneWidget);
    expect(find.text('Save Product'), findsOneWidget);
  });

  testWidgets('Close and Cancel add nothing', (tester) async {
    await _open(tester, const Size(440, 1400));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Save Product'), findsNothing);

    await tester.tap(find.text('Add Product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Save Product'), findsNothing);
    expect(find.text('4 products'), findsOneWidget);
  });

  testWidgets('Edits a product and keeps the rest of it', (tester) async {
    await _openEdit(tester, 'Organic Bananas');
    expect(find.text('Edit Product'), findsOneWidget);
    for (final value in ['Organic Bananas', 'PST-101', '2.49', '324']) {
      expect(find.widgetWithText(TextFormField, value), findsOneWidget);
    }
    expect(find.text('Fresh Produce'), findsOneWidget);

    await tester.enterText(_field('Organic Bananas'), 'Green Bananas');
    await tester.enterText(_field('324'), '0');
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();

    expect(find.text('Green Bananas updated'), findsOneWidget);
    expect(find.text('Organic Bananas'), findsNothing);
    expect(find.text('4 products'), findsOneWidget);
    // Low stock 2 to 3, as the product is now out of stock.
    expect(find.text('3'), findsOneWidget);

    final product = tester
        .widget<ProductCard>(find.byType(ProductCard).first)
        .product;
    expect(product.sku, 'PST-101');
    expect(product.category, 'Fresh Produce');
    expect(product.price, 2.49);
    expect(product.status, StockStatus.outOfStock);
    expect(product.accuracy, 99.4);
    expect(product.icon, 'assets/icons/focus.svg');
  });

  testWidgets('Editing rejects the SKU of another product', (tester) async {
    await _openEdit(tester, 'Organic Bananas');
    await tester.enterText(_field('PST-101'), 'PST-102');
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();
    expect(find.text('Already in use'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PST-101'), findsOneWidget);
  });

  testWidgets('Edits a product whose category is not offered', (tester) async {
    await tester.binding.setSurfaceSize(const Size(440, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: ProductManagementScreen(
          stats: sampleProductStats,
          products: sampleProducts,
          categories: ['Other'],
        ),
      ),
    );
    await tester.tap(find.byTooltip('Edit Sourdough Bread'));
    await tester.pumpAndSettle();
    expect(find.text('Bakery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sheet fits a small phone with keyboard and large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, const Size(320, 568));
    tester.view.viewInsets = FakeViewPadding(
      bottom: 260 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Stock status follows the quantity', () {
    expect(StockStatus.forQuantity(0), StockStatus.outOfStock);
    expect(StockStatus.forQuantity(50), StockStatus.lowStock);
    expect(StockStatus.forQuantity(51), StockStatus.inStock);
  });
}
