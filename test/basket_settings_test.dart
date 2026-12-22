import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/data/sample_devices.dart';
import 'package:snapnshop/screens/basket_settings/basket_settings_screen.dart';

void main() {
  testWidgets('Lists every basket and reports taps', (tester) async {
    final taps = <String>[];
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: BasketSettingsScreen(
          devices: sampleDevices,
          onNotifications: () => taps.add('bell'),
          onRefresh: () => taps.add('refresh'),
          onAddDevice: () => taps.add('add'),
          onDeviceOptions: (d) => taps.add(d.id),
        ),
      ),
    );

    for (final d in sampleDevices) {
      expect(find.text(d.id), findsOneWidget);
    }
    expect(find.text('Online'), findsNWidgets(3));
    expect(find.text('Attention'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.tap(find.text('Refresh'));
    await tester.tap(find.text('Add device'));
    await tester.tap(find.byTooltip('Options for SB-007'));
    expect(taps, ['bell', 'refresh', 'add', 'SB-007']);
  });

  testWidgets('Fits a small phone with large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const BasketSettingsScreen(devices: sampleDevices),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
