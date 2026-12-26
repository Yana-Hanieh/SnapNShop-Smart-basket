import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_bottom_nav.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/buttons.dart';
import 'package:snapnshop/core/widgets/product_thumb.dart';
import 'package:snapnshop/models/order.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({
    super.key,
    this.onNavigationTap,
    this.extraItems = const [],
  });

  final ValueChanged<int>? onNavigationTap;

  /// Items added from "Shop this list again" on a past order.
  final List<OrderItem> extraItems;

  @override
  State<ShoppingListScreen> createState() =>
      _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  static const List<String> _categories = [
    'All',
    'Meat',
    'Dairy',
    'Bakery',
    'Produce',
    'Pantry',
  ];

  String _selectedCategory = 'All';
  String _searchQuery = '';

  // Temporary demo data. Replace with shopping-list data from the backend
  // when API integration is implemented.
  final List<_ShoppingItem> _items = [
    _ShoppingItem('Organic Bananas', 'Produce', ProductKind.apple),
    _ShoppingItem('Greek Yogurt', 'Dairy', ProductKind.milk),
    _ShoppingItem('Eggs', 'Dairy', ProductKind.egg),
    _ShoppingItem('Chicken Breast', 'Meat', ProductKind.leaf),
    _ShoppingItem('Oat Milk', 'Dairy', ProductKind.milk),
  ];

  @override
  void initState() {
    super.initState();
    for (final item in widget.extraItems) {
      final known = _items.any((i) => i.name.toLowerCase() == item.name.toLowerCase());
      if (!known) _items.add(_ShoppingItem(item.name, _listCategory(item.category), item.kind));
    }
  }

  /// Order aisle -> this list's category name.
  static String _listCategory(ItemCategory category) => switch (category) {
        ItemCategory.dairy => 'Dairy',
        ItemCategory.bakery => 'Bakery',
        ItemCategory.produce => 'Produce',
        ItemCategory.pantry => 'Pantry',
      };

  Color _categoryColor(String category) {
    switch (category) {
      case 'All':
        return const Color(0xFFF5F5F0);
      case 'Meat':
        return const Color(0xFFF0B7C8);
      case 'Dairy':
        return const Color(0xFFBFE4F1);
      case 'Bakery':
        return AppColors.butter;
      case 'Produce':
        return AppColors.sage;
      case 'Pantry':
        return AppColors.lavender;
      default:
        return AppColors.white;
    }
  }

  List<_ShoppingItem> get _filteredItems {
    return _items.where((item) {
      final matchesCategory = _selectedCategory == 'All' ||
          item.category == _selectedCategory;

      final matchesSearch =
          item.name.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              );

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _toggleItem(_ShoppingItem item, bool? checked) {
    if (checked == null) return;

    setState(() {
      _items.remove(item);
      item.isChecked = checked;

      // Keep unchecked items first and checked items at the end.
      final firstCheckedIndex =
          _items.indexWhere((element) => element.isChecked);

      if (checked) {
        _items.add(item);
      } else if (firstCheckedIndex == -1) {
        _items.add(item);
      } else {
        _items.insert(firstCheckedIndex, item);
      }
    });
  }

  void _removeItem(_ShoppingItem item) {
    setState(() {
      _items.remove(item);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showAddItemDialog() async {
    final nameController = TextEditingController();
    String category = 'Produce';

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, updateDialog) {
              return AlertDialog(
                backgroundColor: AppColors.white,
                title: const Text('Add an item'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Item name',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: _categories
                          .where((value) => value != 'All')
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          updateDialog(() => category = value);
                        }
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      final name = nameController.text.trim();

                      if (name.isEmpty) return;

                      setState(() {
                        _items.add(
                          _ShoppingItem(
                            name,
                            category,
                            _kindForCategory(category),
                          ),
                        );

                        _selectedCategory = 'All';
                        _searchQuery = '';
                        _searchController.clear();
                      });

                      Navigator.pop(dialogContext);
                    },
                    child: const Text(
                      'Add',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
    }
  }

  ProductKind _kindForCategory(String category) {
    switch (category) {
      case 'Meat':
        return ProductKind.leaf;
      case 'Dairy':
        return ProductKind.milk;
      case 'Bakery':
        return ProductKind.bread;
      case 'Pantry':
        return ProductKind.jar;
      default:
        return ProductKind.apple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Shopping List',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search your list',
                  hintStyle: const TextStyle(
                    color: AppColors.placeholder,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.muted,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.line,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.line,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.pistachio,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Category filters
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = _selectedCategory == category;

                    final chipColor = !selected
                          ? AppColors.white
                          : category == 'All'
                              ? AppColors.pistachio
                              : _categoryColor(category);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? chipColor : AppColors.line,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Shopping list items
              Expanded(
                child: _items.isEmpty
                    ? _buildEmptyState()
                    : products.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching items found',
                              style: TextStyle(
                                color: AppColors.muted,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(
                              bottom: 12,
                            ),
                            itemCount: products.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              return _buildItemCard(products[index]);
                            },
                          ),
              ),

              const SizedBox(height: 12),

              PrimaryButton(
                label: 'Add Item',
                icon: Icons.add_rounded,
                onPressed: _showAddItemDialog,
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTap: widget.onNavigationTap ?? (_) {},
      ),
    );
  }

  Widget _buildItemCard(_ShoppingItem item) {
    return AnimatedOpacity(
      key: ObjectKey(item),
      duration: const Duration(milliseconds: 200),
      opacity: item.isChecked ? 0.65 : 1.0,
      child: AppCard(
        radius: 16,
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            // Thumbnail, name/category, checkbox on the right
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 18, 16),
              child: Row(
                children: [
                  ProductThumb(
                    item.kind,
                    size: 46,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.charcoal,
                            decoration: item.isChecked
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                          child: Text(item.name),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _categoryColor(item.category),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item.category,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Checkbox(
                    value: item.isChecked,
                    activeColor: AppColors.darkGreen,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                    onChanged: (value) {
                      _toggleItem(item, value);
                    },
                  ),
                ],
              ),
            ),

            // Remove button pinned to the top-right corner
            Positioned(
              top: 4,
              right: 4,
              child: Tooltip(
                message: 'Remove item',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    _removeItem(item);
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket_outlined,
            size: 65,
            color: AppColors.pistachio,
          ),
          SizedBox(height: 16),
          Text(
            'Your list is empty',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Start adding items to build your list',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShoppingItem {
  _ShoppingItem(this.name, this.category, this.kind);

  final String name;
  final String category;
  final ProductKind kind;

  bool isChecked = false;
}
