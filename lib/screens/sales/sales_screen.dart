import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/sales.dart';

import 'sales_style.dart';
import 'widgets/revenue_breakdown_card.dart';
import 'widgets/revenue_card.dart';
import 'widgets/sales_header.dart';
import 'widgets/top_products_card.dart';
import 'widgets/transactions_card.dart';

/// Sales overview: revenue, a chart to explore it, the best sellers and the
/// latest transactions. The period button changes everything but the latter.
class SalesScreen extends StatefulWidget {
  const SalesScreen({
    super.key,
    required this.periods,
    required this.transactions,
    this.onNotifications,
  });

  /// The periods to choose from. The first one is shown at the start.
  final List<SalesPeriod> periods;
  final List<SalesTransaction> transactions;
  final VoidCallback? onNotifications;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final period = widget.periods[_index];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: SalesColors.page,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  SalesHeader(
                    periods: [for (final p in widget.periods) p.label],
                    selected: _index,
                    onSelected: (i) => setState(() => _index = i),
                    onNotifications: widget.onNotifications,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        8,
                        10,
                        28 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          RevenueCard(period: period),
                          const SizedBox(height: 18),
                          // The key drops the tapped bar with its period.
                          RevenueBreakdownCard(
                            key: ValueKey(_index),
                            points: period.points,
                            interval: period.interval,
                          ),
                          const SizedBox(height: 18),
                          TopProductsCard(products: period.topProducts),
                          const SizedBox(height: 18),
                          TransactionsCard(transactions: widget.transactions),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
