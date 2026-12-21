import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/widgets/app_bottom_nav.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/models/order.dart';

import 'widgets/filter_chips.dart';
import 'widgets/order_card.dart';
import 'widgets/order_search_field.dart';

enum OrderSort { newest, oldest, highest }

/// Order history screen (design option 1, "clean order list").
///
/// Search by item, receipt or basket number, filter with chips, and orders are
/// grouped by month. [onOrderTap] opens the Past order detail screen.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key, required this.orders, this.onOrderTap, this.onTabSelected, this.now});

  final List<Order> orders;
  final ValueChanged<Order>? onOrderTap;

  /// Called when another bottom tab (Home, Lists, Profile) is tapped.
  final ValueChanged<int>? onTabSelected;

  /// Today's date, used by the "This month" filter. Defaults to the real date.
  final DateTime? now;

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  OrderFilter _filter = OrderFilter.all;
  OrderSort _sort = OrderSort.newest;
  String _query = '';

  bool _matches(Order o) {
    final now = widget.now ?? DateTime.now();
    final passesFilter = switch (_filter) {
      OrderFilter.all => true,
      OrderFilter.thisMonth => o.date.year == now.year && o.date.month == now.month,
      OrderFilter.underBudget => o.budgetLeft != null && !o.overBudget,
      OrderFilter.overBudget => o.overBudget,
    };
    if (!passesFilter) return false;
    final q = _query.trim().toLowerCase().replaceAll('#', '');
    if (q.isEmpty) return true;
    return o.receiptNo.toLowerCase().contains(q) ||
        o.basketLabel.contains(q) ||
        o.items.any((i) => i.name.toLowerCase().contains(q));
  }

  List<Order> get _visible {
    final list = widget.orders.where(_matches).toList();
    switch (_sort) {
      case OrderSort.newest:
        list.sort((a, b) => b.date.compareTo(a.date));
      case OrderSort.oldest:
        list.sort((a, b) => a.date.compareTo(b.date));
      case OrderSort.highest:
        list.sort((a, b) => b.total.compareTo(a.total));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final orders = _visible;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('My orders', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                    ),
                    _SortButton(value: _sort, onChanged: (s) => setState(() => _sort = s)),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: OrderSearchField(onChanged: (q) => setState(() => _query = q)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilterChips(selected: _filter, onSelected: (f) => setState(() => _filter = f)),
              ),
            ),
            if (orders.isEmpty)
              const SliverFillRemaining(hasScrollBody: false, child: _EmptyState())
            else
              ..._monthSections(orders),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 2,
        onTap: (i) {
          if (i != 2) widget.onTabSelected?.call(i);
        },
      ),
    );
  }

  /// One header ("DECEMBER 2026 ... ₺1,248.30") plus its order cards per month.
  List<Widget> _monthSections(List<Order> orders) {
    final groups = <String, List<Order>>{};
    for (final o in orders) {
      groups.putIfAbsent(formatMonthYear(o.date), () => []).add(o);
    }
    return [
      for (final entry in groups.entries) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionLabel(
              entry.key,
              trailing: Text(
                lira(entry.value.fold(0.0, (sum, o) => sum + o.total)),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        SliverList.separated(
          itemCount: entry.value.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OrderCard(order: entry.value[i], onTap: () => widget.onOrderTap?.call(entry.value[i])),
          ),
        ),
      ],
    ];
  }
}

/// White square button at the top right. Opens a menu to change the sort order.
class _SortButton extends StatelessWidget {
  const _SortButton({required this.value, required this.onChanged});

  final OrderSort value;
  final ValueChanged<OrderSort> onChanged;

  static const _labels = {
    OrderSort.newest: 'Newest first',
    OrderSort.oldest: 'Oldest first',
    OrderSort.highest: 'Highest total',
  };

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<OrderSort>(
      tooltip: 'Sort orders',
      initialValue: value,
      onSelected: onChanged,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (_) => [for (final e in _labels.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: const Icon(Icons.tune_rounded, size: 20, color: AppColors.charcoal),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 40, color: AppColors.placeholder),
          SizedBox(height: 12),
          Text('No orders found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text(
            'Try another search or filter.',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
