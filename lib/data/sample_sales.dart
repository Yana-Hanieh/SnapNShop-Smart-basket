import 'package:snapnshop/models/sales.dart';

/// Placeholder sales, used until the app reads real orders.
/// The first period is the one shown when the screen opens.
const sampleSalesPeriods = [
  SalesPeriod(
    label: 'This Week',
    change: 18.4,
    points: [
      SalesPoint('Mon', revenue: 1573.50, orders: 33),
      SalesPoint('Tue', revenue: 1993, orders: 42),
      SalesPoint('Wed', revenue: 1713, orders: 36),
      SalesPoint('Thu', revenue: 2413, orders: 51),
      SalesPoint('Fri', revenue: 3140, orders: 66),
      SalesPoint('Sat', revenue: 2518, orders: 53),
      SalesPoint('Sun', revenue: 1470, orders: 31),
    ],
    topProducts: [
      ProductSales(name: 'Organic Bananas', unitsSold: 310, revenue: 5735),
      ProductSales(
        name: 'Artisan Sourdough Bread',
        unitsSold: 218,
        revenue: 6104,
      ),
      ProductSales(
        name: 'Greek Yogurt Family Pack',
        unitsSold: 174,
        revenue: 3828,
      ),
      ProductSales(name: 'Whole Milk 1L', unitsSold: 152, revenue: 1368),
      ProductSales(name: 'Free-Range Eggs', unitsSold: 121, revenue: 1452),
    ],
  ),
  SalesPeriod(
    label: 'Last Week',
    change: 6.2,
    points: [
      SalesPoint('Mon', revenue: 1402.30, orders: 30),
      SalesPoint('Tue', revenue: 1655, orders: 36),
      SalesPoint('Wed', revenue: 1580, orders: 34),
      SalesPoint('Thu', revenue: 1890, orders: 41),
      SalesPoint('Fri', revenue: 2460, orders: 53),
      SalesPoint('Sat', revenue: 2215, orders: 48),
      SalesPoint('Sun', revenue: 1315, orders: 29),
    ],
    topProducts: [
      ProductSales(name: 'Organic Bananas', unitsSold: 265, revenue: 4902.50),
      ProductSales(
        name: 'Artisan Sourdough Bread',
        unitsSold: 190,
        revenue: 5320,
      ),
      ProductSales(name: 'Whole Milk 1L', unitsSold: 163, revenue: 1467),
      ProductSales(
        name: 'Greek Yogurt Family Pack',
        unitsSold: 151,
        revenue: 3322,
      ),
    ],
  ),
  SalesPeriod(
    label: 'This Month',
    change: -3.1,
    interval: 'weekly',
    points: [
      SalesPoint('Week 1', revenue: 13240, orders: 288),
      SalesPoint('Week 2', revenue: 14105.50, orders: 305),
      SalesPoint('Week 3', revenue: 12517.30, orders: 271),
      SalesPoint('Week 4', revenue: 14820.50, orders: 312),
    ],
    topProducts: [
      ProductSales(name: 'Organic Bananas', unitsSold: 1180, revenue: 21830),
      ProductSales(
        name: 'Artisan Sourdough Bread',
        unitsSold: 842,
        revenue: 23576,
      ),
      ProductSales(
        name: 'Greek Yogurt Family Pack',
        unitsSold: 668,
        revenue: 14696,
      ),
      ProductSales(name: 'Whole Milk 1L', unitsSold: 610, revenue: 5490),
      ProductSales(name: 'Free-Range Eggs', unitsSold: 477, revenue: 5724),
    ],
  ),
];

/// Newest first.
const sampleTransactions = [
  SalesTransaction(
    id: 'SB-81942',
    customer: 'Layla Al-Harbi',
    timeLabel: '12m ago',
    amount: 82,
    status: TransactionStatus.completed,
  ),
  SalesTransaction(
    id: 'SB-81941',
    customer: 'Noah Bennett',
    timeLabel: '41m ago',
    amount: 54,
    status: TransactionStatus.processing,
  ),
  SalesTransaction(
    id: 'SB-81940',
    customer: 'Sara Mansour',
    timeLabel: '2h ago',
    amount: 114.50,
    status: TransactionStatus.review,
  ),
  SalesTransaction(
    id: 'SB-81939',
    customer: 'Chloe Kim',
    timeLabel: '3h ago',
    amount: 28,
    status: TransactionStatus.completed,
  ),
];
