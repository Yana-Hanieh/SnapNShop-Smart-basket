import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/data/sample_product_stats.dart';
import 'package:snapnshop/data/sample_products.dart';
import 'package:snapnshop/screens/product_management/product_management_screen.dart';
import 'package:snapnshop/screens/product_management/widgets/product_card.dart';

Future<List<String>> _pump(
  WidgetTester tester,
  Size size, {
  bool exportFails = false,
}) async {
  final taps = <String>[];
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: ProductManagementScreen(
        stats: sampleProductStats,
        products: sampleProducts,
        onFilter: () => taps.add('filter'),
        exportProducts: (products, _) async {
          if (exportFails) throw Exception('no share sheet');
          taps.add('export ${products.length}');
        },
        onEditProduct: (p) => taps.add(p.sku),
      ),
    ),
  );
  return taps;
}

void main() {
  testWidgets('Lists every product and reports taps', (tester) async {
    final taps = await _pump(tester, const Size(700, 1400));
    expect(find.byType(ProductCard), findsNWidgets(4));
    expect(find.text('4 products'), findsOneWidget);
    expect(find.text(r'$2.49'), findsOneWidget);
    expect(find.text('(324)'), findsOneWidget);

    await tester.tap(find.byTooltip('Filter products'));
    await tester.tap(find.byTooltip('Export product data'));
    await tester.tap(find.byTooltip('Edit Sourdough Bread'));
    expect(taps, ['filter', 'export 4', 'PST-103']);
  });

  testWidgets('Searches by name or SKU', (tester) async {
    await _pump(tester, const Size(700, 1400));
    await tester.enterText(find.byType(TextField), 'milk');
    await tester.pump();
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('Whole Milk 1L'), findsOneWidget);
    expect(find.text('1 product'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'pst-104');
    await tester.pump();
    expect(find.text('Greek Yogurt'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('Filters by stock, together with the search', (tester) async {
    await _pump(tester, const Size(700, 1400));
    await tester.tap(find.text('In Stock').first);
    await tester.pump();
    expect(find.byType(ProductCard), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'yogurt');
    await tester.pump();
    expect(find.byType(ProductCard), findsNothing);

    await tester.tap(find.text('All Items'));
    await tester.pump();
    expect(find.text('Greek Yogurt'), findsOneWidget);
  });

  testWidgets('Exports only the listed products', (tester) async {
    final taps = await _pump(tester, const Size(700, 1400));
    await tester.enterText(find.byType(TextField), 'milk');
    await tester.pump();
    await tester.tap(find.byTooltip('Export product data'));
    expect(taps, ['export 1']);

    // Nothing to export when the list is empty.
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    await tester.tap(find.byTooltip('Export product data'));
    expect(taps, ['export 1']);
  });

  testWidgets('Exports the new list right after a filter tap', (tester) async {
    final taps = await _pump(tester, const Size(700, 1400));
    await tester.tap(find.text('Low Stock').first);
    // No pump: the screen has not been redrawn yet.
    await tester.tap(find.byTooltip('Export product data'));
    expect(taps, ['export 1']);
  });

  testWidgets('Says so when the export fails', (tester) async {
    await _pump(tester, const Size(700, 1400), exportFails: true);
    await tester.tap(find.byTooltip('Export product data'));
    await tester.pump();
    expect(find.text('Could not export the products'), findsOneWidget);
  });

  testWidgets('Fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, const Size(320, 568));
    expect(tester.takeException(), isNull);
    // Lazily built, so scroll to the end to lay out every card.
    await tester.dragUntilVisible(
      find.text('Greek Yogurt'),
      find.byType(CustomScrollView),
      const Offset(0, -200),
    );
    expect(tester.takeException(), isNull);
  });
}
