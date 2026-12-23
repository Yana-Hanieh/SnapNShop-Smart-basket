import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/data/sample_sales.dart';
import 'package:snapnshop/screens/sales/sales_screen.dart';
import 'package:snapnshop/screens/sales/widgets/revenue_card.dart';

Future<List<String>> _pump(WidgetTester tester, Size size) async {
  final taps = <String>[];
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: SalesScreen(
        periods: sampleSalesPeriods,
        transactions: sampleTransactions,
        onNotifications: () => taps.add('bell'),
      ),
    ),
  );
  return taps;
}

Future<void> _choosePeriod(WidgetTester tester, String period) async {
  await tester.tap(find.byTooltip('Choose period'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(period).last);
  await tester.pumpAndSettle();
}

void main() {
  const tall = Size(403, 1900);

  testWidgets('Shows the figures of the first period', (tester) async {
    final taps = await _pump(tester, tall);
    expect(find.text(r'$14,820.50'), findsOneWidget);
    expect(tester.getSize(find.byType(RevenueCard)).height, 260);
    expect(find.text('+18.4%'), findsOneWidget);
    expect(find.text('312'), findsOneWidget);
    expect(find.text(r'$47.50'), findsOneWidget);
    expect(find.text('Fri (Peak)'), findsOneWidget);
    expect(find.text(r'$3,140.00'), findsOneWidget);
    expect(find.text('#SB-81942 · 12m ago'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    expect(taps, ['bell']);
  });

  testWidgets('Inspects bars, for revenue and for orders', (tester) async {
    await _pump(tester, tall);
    await tester.tap(find.text('Mon'));
    await tester.pumpAndSettle();
    expect(find.text('Fri (Peak)'), findsNothing);
    expect(find.text(r'$1,573.50'), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('33 orders'), findsOneWidget);

    await tester.tap(find.text('Fri'));
    await tester.pumpAndSettle();
    expect(find.text('Fri (Peak)'), findsOneWidget);
    expect(find.text('66 orders'), findsOneWidget);
  });

  testWidgets('Changes the period and drops the tapped bar', (tester) async {
    await _pump(tester, tall);
    await tester.tap(find.text('Mon'));
    await tester.pumpAndSettle();
    await _choosePeriod(tester, 'Last Week');
    expect(find.text(r'$12,517.30'), findsOneWidget);
    expect(find.text('Fri (Peak)'), findsOneWidget);
    expect(find.text(r'$2,460.00'), findsOneWidget);

    await _choosePeriod(tester, 'This Month');
    expect(find.text('-3.1%'), findsOneWidget);
    expect(find.text('Week 4 (Peak)'), findsOneWidget);
    expect(find.text('Tap any bar to inspect weekly sales'), findsOneWidget);
  });

  testWidgets('See All shows every product, Show Less hides them', (
    tester,
  ) async {
    await _pump(tester, tall);
    expect(find.text('Whole Milk 1L'), findsNothing);
    await tester.tap(find.text('See All'));
    await tester.pumpAndSettle();
    expect(find.text('Whole Milk 1L'), findsOneWidget);
    expect(find.text('#5 Best'), findsOneWidget);

    await tester.tap(find.text('Show Less'));
    await tester.pumpAndSettle();
    expect(find.text('Whole Milk 1L'), findsNothing);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(1200, 800), 1.0),
  ]) {
    testWidgets('Fits ${size.width} wide at text scale $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester, size);
      expect(tester.takeException(), isNull);
      await _choosePeriod(tester, 'This Month');
      expect(tester.takeException(), isNull);
    });
  }
}
