import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/models/order.dart';

/// Sage card at the top of the receipt: tick, amount paid, confetti and chips.
class ReceiptHero extends StatelessWidget {
  const ReceiptHero({super.key, required this.order});

  final Order order;

  // (left or right, top, colour, rotation in degrees). Negative x = from the right edge.
  static const _confetti = [
    (24.0, 18.0, AppColors.butter, 20.0),
    (70.0, 60.0, AppColors.lavender, -30.0),
    (-40.0, 22.0, AppColors.white, 40.0),
    (-80.0, 70.0, AppColors.pistachio, -15.0),
    (-24.0, 110.0, AppColors.butter, 70.0),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.sage, borderRadius: BorderRadius.circular(24)),
      child: Stack(
        children: [
          for (final (x, y, color, angle) in _confetti)
            Positioned(
              left: x >= 0 ? x : null,
              right: x < 0 ? -x : null,
              top: y,
              child: Transform.rotate(
                angle: angle * math.pi / 180,
                child: Container(
                  width: 8,
                  height: 14,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: Column(
              children: [
                const _AnimatedTick(),
                const SizedBox(height: 10),
                const Text(
                  'You paid',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF5E6650)),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    lira(order.total),
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1),
                  ),
                ),
                const SizedBox(height: 2),
                const Text('Payment successful 🎉', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip('Basket ${order.basketLabel}'),
                    _Chip('${order.itemCount} items'),
                    _Chip(order.paidWith),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White circle with a tick that pops in when the screen opens.
class _AnimatedTick extends StatelessWidget {
  const _AnimatedTick();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.white.withValues(alpha: 0.4), spreadRadius: 10)],
        ),
        child: const Icon(Icons.check_rounded, size: 34, color: AppColors.charcoal),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
