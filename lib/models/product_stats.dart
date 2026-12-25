/// Summary figures shown at the top of the product management screen.
class ProductStats {
  const ProductStats({
    required this.totalProducts,
    required this.categories,
    required this.lowStockItems,
    required this.recognitionAccuracy,
    required this.weeklyAccuracyChange,
    required this.detectionsToday,
    required this.manualReviews,
  });

  final int totalProducts;
  final int categories;
  final int lowStockItems;

  /// In percent, for example 98.7.
  final double recognitionAccuracy;

  /// In percentage points, compared with last week. Negative when it dropped.
  final double weeklyAccuracyChange;

  final int detectionsToday;
  final int manualReviews;

  ProductStats copyWith({int? totalProducts, int? lowStockItems}) =>
      ProductStats(
        totalProducts: totalProducts ?? this.totalProducts,
        categories: categories,
        lowStockItems: lowStockItems ?? this.lowStockItems,
        recognitionAccuracy: recognitionAccuracy,
        weeklyAccuracyChange: weeklyAccuracyChange,
        detectionsToday: detectionsToday,
        manualReviews: manualReviews,
      );
}
