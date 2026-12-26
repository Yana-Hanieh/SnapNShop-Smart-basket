import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// Screen 05 - Item detail (FR-06, FR-10, FR-12).
/// There is NO "Add to cart" button: the basket camera adds products by itself.
/// All values below are sample data (Cheddar 200g). Later they come from the
/// database through the backend.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key});

  // sample data
  static const _name = 'Cheddar 200g';
  static const _price = '₺64.50';
  static const _hasDietaryConflict = true;
  static const _nutrition = [
    ('403', 'Calories'),
    ('25 g', 'Protein'),
    ('1.3 g', 'Carbs'),
    ('33 g', 'Fat'),
  ];

  void _openAlternatives(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SnColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => const _AlternativesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: SnColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: SnColors.greenLight),
                      ),
                      child: const Icon(Icons.arrow_back, size: 20),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Product details',
                      textAlign: TextAlign.center,
                      style: snText(18, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                children: [
                  // product image
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: SnColors.butterLight,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(Icons.egg_alt_outlined, size: 90, color: SnColors.butter),
                  ),
                  const SizedBox(height: 20),
                  Text(_name, style: snText(24, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_price, style: snText(22, weight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('per 200 g pack', style: snText(13, opacity: 0.7)),
                      ),
                    ],
                  ),
                  if (_hasDietaryConflict) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: SnColors.pinkLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: SnColors.pink),
                        ),
                        child: Text('! Contains lactose',
                            style: snText(12, weight: FontWeight.w700)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  // quantity in basket (read only)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: SnColors.greenLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('In your basket: 1', style: snText(15, weight: FontWeight.w700)),
                        Text('Detected automatically', style: snText(12, opacity: 0.7)),
                      ],
                    ),
                  ),
                  if (_hasDietaryConflict) ...[
                    const SizedBox(height: 16),
                    SoftCard(
                      color: SnColors.pinkLight,
                      borderColor: SnColors.pink,
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: SnColors.pink,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.priority_high, size: 18, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dietary warning',
                                    style: snText(15, weight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(
                                  'Contains lactose. This conflicts with your lactose-free preference.',
                                  style: snText(13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text('Nutrition (per 100 g)', style: snText(18, weight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                    child: Row(
                      children: [
                        for (final n in _nutrition)
                          Expanded(
                            child: Column(
                              children: [
                                Text(n.$1, style: snText(18, weight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(n.$2, style: snText(12, opacity: 0.7)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: PrimaryButton(
                label: 'See alternatives',
                onPressed: () => _openAlternatives(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with TWO separate sections (budget vs dietary),
/// as the requirements say: FR-10 cheaper, FR-12 dietary-compatible.
class _AlternativesSheet extends StatelessWidget {
  const _AlternativesSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: SnColors.greenLight,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Alternatives', style: snText(20, weight: FontWeight.w700)),
            const SizedBox(height: 20),
            Text('Cheaper options', style: snText(15, weight: FontWeight.w700)),
            Text('Shown because your budget is exceeded', style: snText(12, opacity: 0.7)),
            const SizedBox(height: 10),
            const _AltRow(
              tileColor: SnColors.butterLight,
              name: 'Cheddar 200g (store brand)',
              detail: '200 g · lower price',
              price: '₺49.90',
              pill: 'Save ₺14.60',
              pillColor: SnColors.butterLight,
            ),
            const SizedBox(height: 20),
            Text('Dietary-compatible options', style: snText(15, weight: FontWeight.w700)),
            Text('Matches your lactose-free preference', style: snText(12, opacity: 0.7)),
            const SizedBox(height: 10),
            const _AltRow(
              tileColor: SnColors.lavenderLight,
              name: 'Lactose-free cheddar 200g',
              detail: '200 g · lactose-free',
              price: '₺72.00',
              pill: 'Lactose-free',
              pillColor: SnColors.greenLight,
            ),
            const SizedBox(height: 20),
            OutlineButtonSn(
              label: 'Keep current product',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _AltRow extends StatelessWidget {
  final Color tileColor;
  final String name;
  final String detail;
  final String price;
  final String pill;
  final Color pillColor;

  const _AltRow({
    required this.tileColor,
    required this.name,
    required this.detail,
    required this.price,
    required this.pill,
    required this.pillColor,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(12),
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.egg_alt_outlined, size: 26, color: SnColors.charcoal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: snText(14, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(detail, style: snText(12, opacity: 0.7)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: snText(15, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(pill, style: snText(11, weight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
