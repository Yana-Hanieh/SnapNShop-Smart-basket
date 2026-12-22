import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/sales.dart';

import '../../basket_settings/basket_settings_style.dart' show hairline;
import '../../product_management/product_management_format.dart';
import '../sales_style.dart';
import 'sales_parts.dart';

enum _Metric {
  revenue('Revenue'),
  orders('Orders');

  const _Metric(this.label);

  final String label;

  num of(SalesPoint point) => switch (this) {
    revenue => point.revenue,
    orders => point.orders,
  };

  String format(SalesPoint point) => switch (this) {
    revenue => money(point.revenue),
    orders => counted(point.orders, 'order', 'orders'),
  };
}

/// Bar chart of the revenue or the orders. Tapping a bar shows its figure.
class RevenueBreakdownCard extends StatefulWidget {
  const RevenueBreakdownCard({
    super.key,
    required this.points,
    required this.interval,
  });

  final List<SalesPoint> points;

  /// What one bar covers, for example "daily".
  final String interval;

  @override
  State<RevenueBreakdownCard> createState() => _RevenueBreakdownCardState();
}

class _RevenueBreakdownCardState extends State<RevenueBreakdownCard> {
  static const _barColors = [
    AppColors.pistachio,
    AppColors.sage,
    AppColors.lavender,
    AppColors.butter,
    AppColors.lavender,
    AppColors.sage,
    AppColors.pistachio,
  ];

  _Metric _metric = _Metric.revenue;

  /// The tapped bar. Until one is tapped, the highest bar is selected.
  int? _tapped;

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final values = [for (final p in points) _metric.of(p)];
    final highest = values.reduce(max);
    final peak = values.indexOf(highest);
    final selected = _tapped ?? peak;
    return SalesCard(
      bottomPadding: 16.5,
      children: [
        // A Wrap, so the toggle moves down when large text needs the room.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Revenue Breakdown', style: SalesText.heading),
                const SizedBox(height: 3),
                Text(
                  'Tap any bar to inspect ${widget.interval} sales',
                  style: SalesText.note,
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: _MetricToggle(
                selected: _metric,
                onSelected: (m) => setState(() => _metric = m),
              ),
            ),
          ],
        ),
        const SizedBox(height: 17),
        _SelectedBar(
          label:
              '${points[selected].label}${selected == peak ? ' (Peak)' : ''}',
          value: _metric.format(points[selected]),
        ),
        const SizedBox(height: 22.5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              for (final (i, point) in points.indexed) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: _Bar(
                    label: point.label,
                    value: _metric.format(point),
                    fraction: highest == 0 ? 0 : values[i] / highest,
                    color: _barColors[i % _barColors.length],
                    selected: i == selected,
                    onPressed: () => setState(() => _tapped = i),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricToggle extends StatelessWidget {
  const _MetricToggle({required this.selected, required this.onSelected});

  final _Metric selected;
  final ValueChanged<_Metric> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SalesColors.softLavender,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final metric in _Metric.values)
            Semantics(
              selected: metric == selected,
              child: SalesPill(
                label: metric.label,
                color: metric == selected
                    ? AppColors.butter
                    : SalesColors.softLavender,
                style: metric == selected
                    ? SalesText.toggle
                    : SalesText.toggle.copyWith(color: SalesColors.muted),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                radius: 11,
                onPressed: () => onSelected(metric),
              ),
            ),
        ],
      ),
    );
  }
}

/// Name and figure of the selected bar.
class _SelectedBar extends StatelessWidget {
  const _SelectedBar({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: SalesColors.selectionCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SalesColors.line, width: hairline),
        ),
        child: Row(
          children: [
            const SalesDot(color: AppColors.lavender, size: 13),
            const SizedBox(width: 9),
            Expanded(child: Text(label, style: SalesText.label)),
            const SizedBox(width: 9),
            Text(value, style: SalesText.label),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  static const _areaHeight = 145.0;
  static const _highest = 135.2;
  static const _lowest = 28.0;
  static const _duration = Duration(milliseconds: 250);

  final String label;
  final String value;

  /// Height compared with the highest bar, from 0 to 1.
  final double fraction;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $value',
      excludeSemantics: true,
      onTap: onPressed,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Column(
            children: [
              SizedBox(
                height: _areaHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  // The selected bar is lifted and slightly narrower.
                  child: AnimatedContainer(
                    duration: _duration,
                    curve: Curves.easeOut,
                    width: selected ? 34.3 : 36,
                    height: max(_lowest, fraction * _highest),
                    margin: EdgeInsets.only(bottom: selected ? 3 : 0),
                    decoration: BoxDecoration(
                      color: selected ? SalesColors.selectedBar : color,
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: selected
                      ? SalesText.strong
                      : SalesText.strong.copyWith(color: SalesColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
