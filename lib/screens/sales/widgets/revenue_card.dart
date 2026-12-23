import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/sales.dart';

import '../../product_management/product_management_format.dart';
import '../sales_style.dart';
import 'sales_parts.dart';

/// Green card with the revenue, its change, the orders and the average order.
class RevenueCard extends StatelessWidget {
  const RevenueCard({super.key, required this.period});

  final SalesPeriod period;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 260),
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.sage, AppColors.pistachio],
          stops: [0.49177, 0.99854],
        ),
        boxShadow: const [
          BoxShadow(color: SalesColors.revenueShadow, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('TOTAL NET REVENUE', style: SalesText.revenueLabel),
              ),
              const SizedBox(width: 8),
              _ChangePill(change: period.change),
            ],
          ),
          const SizedBox(height: 19),
          // Long figures shrink instead of breaking over two lines.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(money(period.revenue), style: SalesText.revenue),
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Stat(
                    dot: AppColors.lavender,
                    label: 'Total Orders',
                    value: grouped(period.orders),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Stat(
                    dot: AppColors.butter,
                    label: 'Avg. Order Value',
                    value: money(period.averageOrder),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangePill extends StatelessWidget {
  const _ChangePill({required this.change});

  final double change;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 31),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: SalesColors.softLavender,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The arrow points down when the revenue fell.
          RotatedBox(
            quarterTurns: change < 0 ? 2 : 0,
            child: SvgPicture.asset('assets/icons/trend.svg'),
          ),
          const SizedBox(width: 5),
          Text(
            '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
            style: SalesText.strong,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.dot, required this.label, required this.value});

  final Color dot;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: SalesColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SalesDot(color: dot, size: 9),
                const SizedBox(width: 8),
                Expanded(child: Text(label, style: SalesText.statLabel)),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: SalesText.statValue),
            ),
          ],
        ),
      ),
    );
  }
}
