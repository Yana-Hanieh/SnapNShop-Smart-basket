import 'package:snapnshop/models/order.dart';

// Example orders for the frontend demo. These will come from the backend
// next semester; until then every screen uses this same data.

const _basket07Items = [
  OrderItem(name: 'Whole milk 1L', quantity: 2, unitPrice: 24.95, kind: ProductKind.milk, category: ItemCategory.dairy),
  OrderItem(name: 'Cheddar 200g', unitPrice: 64.50, kind: ProductKind.cheese, category: ItemCategory.dairy),
  OrderItem(name: 'Greek yogurt 500g', unitPrice: 38.50, kind: ProductKind.milk, category: ItemCategory.dairy),
  OrderItem(name: 'Free-range eggs, 10 pk', unitPrice: 52.00, kind: ProductKind.egg, category: ItemCategory.dairy),
  OrderItem(name: 'Sourdough bread', unitPrice: 34.50, kind: ProductKind.bread, category: ItemCategory.bakery),
  OrderItem(name: 'Croissants, 4 pk', unitPrice: 42.00, kind: ProductKind.bread, category: ItemCategory.bakery),
  OrderItem(name: 'Red apples', quantity: 6, unitPrice: 4.50, kind: ProductKind.apple, category: ItemCategory.produce),
  OrderItem(name: 'Baby spinach 200g', unitPrice: 24.90, kind: ProductKind.leaf, category: ItemCategory.produce),
  OrderItem(name: 'Bananas 1kg', unitPrice: 22.90, kind: ProductKind.apple, category: ItemCategory.produce),
  OrderItem(name: 'Cherry tomatoes 250g', unitPrice: 18.90, kind: ProductKind.leaf, category: ItemCategory.produce),
  OrderItem(
    name: 'Penne pasta 500g',
    quantity: 2,
    unitPrice: 14.75,
    kind: ProductKind.jar,
    category: ItemCategory.pantry,
  ),
  OrderItem(name: 'Olive oil 500ml', unitPrice: 64.90, kind: ProductKind.jar, category: ItemCategory.pantry),
  OrderItem(name: 'Oat flakes 500g', unitPrice: 19.25, kind: ProductKind.jar, category: ItemCategory.pantry),
  OrderItem(name: 'Sea salt 750g', unitPrice: 10.00, kind: ProductKind.jar, category: ItemCategory.pantry),
];

/// The order just paid for on the Payment screen.
final latestOrder = Order(
  receiptNo: 'SNS-240871',
  basketNo: 7,
  date: DateTime(2026, 12, 12, 12, 14),
  itemCount: 14,
  total: 486.75,
  paidWith: 'Visa •••• 4821',
  thumbnails: const [ProductKind.milk, ProductKind.bread, ProductKind.apple],
  items: _basket07Items,
  promoCode: 'FRESH10',
  promoDiscount: 12.00,
  vat: 44.25,
  budgetLeft: 13.25,
  pointsEarned: 48,
  pointsBalance: 368,
);

/// Past orders, newest first.
final sampleOrders = <Order>[
  latestOrder,
  Order(
    receiptNo: 'SNS-240563',
    basketNo: 3,
    date: DateTime(2026, 12, 8, 18, 40),
    itemCount: 6,
    total: 212.40,
    paidWith: 'Apple Pay',
    thumbnails: const [ProductKind.egg, ProductKind.leaf],
    budgetLeft: 37.60,
  ),
  Order(
    receiptNo: 'SNS-240198',
    basketNo: 11,
    date: DateTime(2026, 12, 2, 10, 5),
    itemCount: 19,
    total: 549.15,
    paidWith: 'Visa •••• 4821',
    thumbnails: const [ProductKind.apple, ProductKind.milk, ProductKind.egg],
    budgetLeft: -49.15,
  ),
  Order(
    receiptNo: 'SNS-239870',
    basketNo: 5,
    date: DateTime(2026, 11, 28, 17, 22),
    itemCount: 9,
    total: 318.90,
    paidWith: 'Mastercard •••• 1907',
    thumbnails: const [ProductKind.bread, ProductKind.leaf],
    budgetLeft: 31.10,
  ),
];
