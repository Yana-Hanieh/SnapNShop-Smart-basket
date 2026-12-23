import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/data/sample_product_stats.dart';
import 'package:snapnshop/screens/product_management/widgets/product_stats_section.dart';
import 'package:snapnshop/screens/product_management/widgets/stat_card.dart';

Future<void> _pump(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: const Scaffold(
        body: SingleChildScrollView(
          child: ProductStatsSection(stats: sampleProductStats),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Shows the four figures', (tester) async {
    await _pump(tester, const Size(440, 956));
    for (final text in [
      'Total products',
      '4',
      'Across 4 categories',
      'Low stock items',
      '2',
      'Require attention',
      'Recognition accuracy',
      '98.7%',
      '+0.6% this week',
      'Detections today',
      '24,862',
      '328 manual reviews',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('Fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, const Size(320, 568));
    expect(tester.takeException(), isNull);
    final cards = find.byType(StatCard);
    expect(tester.getSize(cards.at(0)), tester.getSize(cards.at(1)));
    expect(tester.getSize(cards.at(2)), tester.getSize(cards.at(3)));
  });
}
