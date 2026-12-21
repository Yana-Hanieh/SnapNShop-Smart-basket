import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

enum OrderFilter {
  all('All'),
  thisMonth('This month'),
  underBudget('Under budget'),
  overBudget('Over budget');

  const OrderFilter(this.label);
  final String label;
}

/// Row of rounded filter chips that scrolls sideways. The selected one is pistachio.
class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.selected, required this.onSelected});

  final OrderFilter selected;
  final ValueChanged<OrderFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final f in OrderFilter.values) ...[
            GestureDetector(
              onTap: () => onSelected(f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: f == selected ? AppColors.pistachio : AppColors.white,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: f == selected ? AppColors.pistachio : AppColors.line),
                ),
                child: Text(f.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
