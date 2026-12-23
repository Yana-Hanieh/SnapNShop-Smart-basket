/// Sales on one bar of the chart: a day, or a week of the month.
class SalesPoint {
  const SalesPoint(this.label, {required this.revenue, required this.orders});

  final String label;

  /// In dollars.
  final double revenue;
  final int orders;
}

/// A product in the best sellers list.
class ProductSales {
  const ProductSales({
    required this.name,
    required this.unitsSold,
    required this.revenue,
  });

  final String name;
  final int unitsSold;

  /// In dollars.
  final double revenue;
}

/// Everything the sales screen shows for one period, such as "This Week".
class SalesPeriod {
  const SalesPeriod({
    required this.label,
    required this.change,
    this.interval = 'daily',
    required this.points,
    required this.topProducts,
  });

  final String label;

  /// Revenue change in percent against the period before. Negative when it fell.
  final double change;

  /// What one bar covers, for example "daily" or "weekly".
  final String interval;

  /// Oldest first. Never empty.
  final List<SalesPoint> points;

  /// Best seller first.
  final List<ProductSales> topProducts;

  double get revenue => points.fold(0, (sum, p) => sum + p.revenue);
  int get orders => points.fold(0, (sum, p) => sum + p.orders);
  double get averageOrder => orders == 0 ? 0 : revenue / orders;
}

enum TransactionStatus {
  completed('Completed'),
  processing('Processing'),
  review('Review');

  const TransactionStatus(this.label);

  final String label;
}

/// One basket paid for by a customer.
class SalesTransaction {
  const SalesTransaction({
    required this.id,
    required this.customer,
    required this.timeLabel,
    required this.amount,
    required this.status,
  });

  final String id;
  final String customer;

  /// For example "12m ago".
  final String timeLabel;

  /// In dollars.
  final double amount;
  final TransactionStatus status;
}
