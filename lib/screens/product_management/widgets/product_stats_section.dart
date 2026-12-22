import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/product_stats.dart';

import '../product_management_format.dart';
import '../product_management_style.dart';
import 'stat_card.dart';

/// The four summary cards at the top of the product management screen.
class ProductStatsSection extends StatelessWidget {
  const ProductStatsSection({super.key, required this.stats});

  final ProductStats stats;

  @override
  Widget build(BuildContext context) {
    final change = stats.weeklyAccuracyChange;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _CardRow(
            left: StatCard(
              icon: 'assets/icons/box.svg',
              color: AppColors.sage,
              tileColor: AppColors.pistachio,
              label: 'Total products',
              value: grouped(stats.totalProducts),
              note:
                  'Across ${counted(stats.categories, 'category', 'categories')}',
            ),
            right: StatCard(
              icon: 'assets/icons/warning.svg',
              color: AppColors.butter,
              tileColor: ProductColors.butterTile,
              label: 'Low stock items',
              value: grouped(stats.lowStockItems),
              note: 'Require attention',
            ),
          ),
          const SizedBox(height: 10),
          _CardRow(
            left: StatCard(
              icon: 'assets/icons/brain.svg',
              color: AppColors.pistachio,
              tileColor: ProductColors.greenTile,
              label: 'Recognition accuracy',
              value: '${stats.recognitionAccuracy.toStringAsFixed(1)}%',
              boldNote: '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
              note: 'this week',
            ),
            right: StatCard(
              icon: 'assets/icons/sync.svg',
              color: AppColors.lavender,
              tileColor: ProductColors.lavenderTile,
              label: 'Detections today',
              value: grouped(stats.detectionsToday),
              note: counted(
                stats.manualReviews,
                'manual review',
                'manual reviews',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two cards of equal width and height.
class _CardRow extends StatelessWidget {
  const _CardRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 10),
          Expanded(child: right),
        ],
      ),
    );
  }
}
