import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/data/sample_activity.dart';
import 'package:snapnshop/models/basket_activity.dart';
import 'package:snapnshop/screens/basket_activity/activity_csv.dart';
import 'package:snapnshop/screens/basket_activity/basket_activity_screen.dart';

Future<List<String>> _pump(
  WidgetTester tester,
  Size size, {
  List<BasketEvent> events = sampleBasketEvents,
  bool exportFails = false,
}) async {
  final taps = <String>[];
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: BasketActivityScreen(
        events: events,
        summary: sampleNetworkSummary,
        exportEvents: (events, origin) async {
          if (exportFails) throw Exception('no share sheet');
          expect(origin.size, const Size.square(42));
          taps.add('export ${events.length}');
        },
        onNotifications: () => taps.add('bell'),
        onRefresh: () => taps.add('refresh'),
      ),
    ),
  );
  return taps;
}

Future<void> _filter(WidgetTester tester, String label) async {
  final button = find.byTooltip('Filter basket activity');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  const tall = Size(440, 1090);

  testWidgets('Shows events and summary, and reports taps', (tester) async {
    final taps = await _pump(tester, tall);
    for (final e in sampleBasketEvents) {
      expect(find.text(e.title), findsOneWidget);
    }
    for (final value in ['41 / 48', '1,284', '3', '18m 42s']) {
      expect(find.text(value), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Export activity'));
    await tester.tap(find.byTooltip('Notifications'));
    await tester.tap(find.text('Refresh network'));
    expect(taps, ['export 6', 'bell', 'refresh']);
  });

  testWidgets('Filters the list and the export, and back to all', (
    tester,
  ) async {
    final taps = await _pump(tester, tall);
    await _filter(tester, 'Needs attention');
    // The menu is closed again, so this finds the summary row and the filter.
    expect(find.text('Needs attention'), findsNWidgets(2));
    expect(find.text('Low battery'), findsOneWidget);
    expect(find.text('Checkout completed'), findsNothing);
    await tester.tap(find.byTooltip('Export activity'));
    expect(taps, ['export 2']);

    await _filter(tester, 'All activity');
    expect(find.text('Checkout completed'), findsOneWidget);
  });

  testWidgets('Says when there is nothing to list or export', (tester) async {
    final taps = await _pump(tester, tall, events: const []);
    expect(find.text('No activity found'), findsOneWidget);
    await tester.tap(find.byTooltip('Export activity'));
    expect(taps, isEmpty);
  });

  testWidgets('Says when the export fails', (tester) async {
    await _pump(tester, tall, exportFails: true);
    await tester.tap(find.byTooltip('Export activity'));
    await tester.pump();
    expect(find.text('Could not export the activity'), findsOneWidget);
  });

  test('Writes a heading and one line per event', () {
    final lines = activityToCsv(sampleBasketEvents).split('\r\n');
    expect(lines.first, 'Event,Details,Type,Time');
    expect(
      lines[1],
      'Checkout completed,14 products recognized,Completed,Just now',
    );
    expect(lines.length, 8); // heading, six events, final line break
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
      await _filter(tester, 'Needs attention');
      expect(tester.takeException(), isNull);
    });
  }
}
