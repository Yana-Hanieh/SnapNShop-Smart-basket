import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/product.dart';

/// Placeholder categories, offered when adding a product.
const sampleProductCategories = [
  'Fresh Produce',
  'Dairy and Eggs',
  'Bakery',
  'Beverages',
];

/// Placeholder products, used until the app reads the real catalogue.
const sampleProducts = [
  Product(
    sku: 'PST-101',
    name: 'Organic Bananas',
    category: 'Fresh Produce',
    price: 2.49,
    status: StockStatus.inStock,
    quantity: 324,
    accuracy: 99.4,
    icon: 'assets/icons/focus.svg',
    tileColor: AppColors.lavender,
  ),
  Product(
    sku: 'PST-102',
    name: 'Whole Milk 1L',
    category: 'Dairy and Eggs',
    price: 3.29,
    status: StockStatus.inStock,
    quantity: 118,
    accuracy: 97.9,
    icon: 'assets/icons/receipt.svg',
    tileColor: AppColors.pistachio,
  ),
  Product(
    sku: 'PST-103',
    name: 'Sourdough Bread',
    category: 'Bakery',
    price: 4.79,
    status: StockStatus.lowStock,
    quantity: 40,
    accuracy: 99.1,
    icon: 'assets/icons/box_dark.svg',
    tileColor: AppColors.butter,
  ),
  Product(
    sku: 'PST-104',
    name: 'Greek Yogurt',
    category: 'Dairy and Eggs',
    price: 2.99,
    status: StockStatus.outOfStock,
    quantity: 0,
    accuracy: 98.2,
    icon: 'assets/icons/box_dark.svg',
    tileColor: AppColors.lavender,
  ),
];
