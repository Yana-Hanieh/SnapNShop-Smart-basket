/// What kind of product an item is. Picks the icon and colour of its thumbnail.
enum ProductKind { milk, cheese, egg, bread, apple, leaf, jar, banana, yogurt, chicken}

/// Picks an icon from the item name. Returns null if nothing matches.
ProductKind? kindFromName(String name) {
  final n = name.toLowerCase();
  if (n.contains('banana')) return ProductKind.banana;
  if (n.contains('yogurt')) return ProductKind.yogurt;
  if (n.contains('chicken')) return ProductKind.chicken;
  if (n.contains('egg')) return ProductKind.egg;
  if (n.contains('milk')) return ProductKind.milk;
  if (n.contains('cheese')) return ProductKind.cheese;
  if (n.contains('bread')) return ProductKind.bread;
  if (n.contains('apple')) return ProductKind.apple;
  return null;
}
/// Shop aisle an item belongs to. The order of the values is the order on screen.
enum ItemCategory {
  dairy('Dairy & eggs'),
  bakery('Bakery'),
  produce('Fruit & veg'),
  pantry('Pantry');

  const ItemCategory(this.label);
  final String label;
}

/// One line on a receipt, like "Whole milk 1L, 2 × ₺24.95".
class OrderItem {
  const OrderItem({
    required this.name,
    required this.unitPrice,
    required this.kind,
    required this.category,
    this.quantity = 1,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final ProductKind kind;
  final ItemCategory category;

  double get lineTotal => quantity * unitPrice;
}

/// A finished shopping trip.
class Order {
  const Order({
    required this.receiptNo,
    required this.basketNo,
    required this.date,
    required this.itemCount,
    required this.total,
    required this.paidWith,
    required this.thumbnails,
    this.items = const [],
    this.promoCode,
    this.promoDiscount = 0,
    this.vat,
    this.budgetLeft,
    this.pointsEarned = 0,
    this.pointsBalance,
    this.store = 'SnapNShop Market',
  });

  /// Shown as "#SNS-240871".
  final String receiptNo;

  /// Smart basket number, shown as "#07".
  final int basketNo;
  final DateTime date;
  final int itemCount;
  final double total;
  final String paidWith;

  /// Up to three product kinds shown as small pictures in the order list.
  final List<ProductKind> thumbnails;

  /// Every item. Can be empty when only the summary has been loaded.
  final List<OrderItem> items;
  final String? promoCode;
  final double promoDiscount;

  /// VAT included in the total.
  final double? vat;

  /// Money left from the shopping budget. Negative means over budget.
  final double? budgetLeft;
  final int pointsEarned;
  final int? pointsBalance;
  final String store;

  /// A copy with some values changed, e.g. the card used once payment is done.
  Order copyWith({String? paidWith, DateTime? date}) => Order(
    receiptNo: receiptNo,
    basketNo: basketNo,
    date: date ?? this.date,
    itemCount: itemCount,
    total: total,
    paidWith: paidWith ?? this.paidWith,
    thumbnails: thumbnails,
    items: items,
    promoCode: promoCode,
    promoDiscount: promoDiscount,
    vat: vat,
    budgetLeft: budgetLeft,
    pointsEarned: pointsEarned,
    pointsBalance: pointsBalance,
    store: store,
  );

  String get basketLabel => '#${basketNo.toString().padLeft(2, '0')}';
  double get subtotal => total + promoDiscount;
  bool get overBudget => (budgetLeft ?? 0) < 0;
}
