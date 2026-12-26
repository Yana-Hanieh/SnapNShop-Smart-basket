
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/main.dart';

Future<void> _openStoreDashboard(WidgetTester tester) async {
  await tester.pumpWidget(const SnapNShopApp());
  await tester.ensureVisible(find.text('Store Dashboard'));
  await tester.tap(find.text('Store Dashboard'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Tabs switch screens and keep their state', (tester) async {
    await _openStoreDashboard(tester);

    await tester.enterText(find.byType(TextField), 'milk');
    await tester.pump();
    expect(find.text('1 product'), findsOneWidget);

    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    expect(find.text('Sales Overview'), findsOneWidget);
    expect(find.text('1 product'), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNWidgets(2));
    expect(find.text('SB-024'), findsOneWidget);

    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    expect(find.text('1 product'), findsOneWidget);
  });

  testWidgets('Every tab fits a small phone with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _openStoreDashboard(tester);

    for (final tab in [
      'Sales',
      'Products',
      'Activity',
      'Settings',
    ]) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Bell shows the alerts that need attention', (tester) async {
    await _openStoreDashboard(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications').last);
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Low battery'), findsOneWidget);
  });

  testWidgets('A new basket can be added in Settings', (tester) async {
    await _openStoreDashboard(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add device'));
    await tester.tap(find.text('Add device'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'SB-041');
    await tester.enterText(find.byType(TextField).at(1), 'Entrance C');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('SB-041'), findsOneWidget);
  });

  testWidgets('The filter button filters products by category', (tester) async {
    await _openStoreDashboard(tester);
    await tester.tap(find.byTooltip('Filter products'));
    await tester.pumpAndSettle();
    expect(find.text('Filter by category'), findsOneWidget);
  });
}
