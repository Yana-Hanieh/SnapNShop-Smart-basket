import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/order.dart';

/// Small rounded label, like "Under budget".
class StatusTag extends StatelessWidget {
  const StatusTag(this.text, {super.key, this.color = AppColors.sage});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.charcoal),
      ),
    );
  }
}

/// "Under budget" in sage, or "₺49 over" in butter.
class BudgetTag extends StatelessWidget {
  const BudgetTag(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    if (order.budgetLeft == null) return const SizedBox.shrink();
    return order.overBudget
        ? StatusTag('₺${(-order.budgetLeft!).round()} over', color: AppColors.butter)
        : const StatusTag('Under budget');
  }
}
