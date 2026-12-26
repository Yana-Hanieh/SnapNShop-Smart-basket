import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Bottom navigation: Home, Lists, Orders, Profile (same as the team's Figma bar).
/// Pass [onTap] to switch tabs. Without it, the other tabs just show a message.
class SnTabBar extends StatelessWidget {
  final int current;
  final ValueChanged<int>? onTap;

  const SnTabBar({super.key, this.current = 0, this.onTap});

  static const _icons = [
    Icons.home_outlined,
    Icons.list_alt_outlined,
    Icons.receipt_long_outlined,
    Icons.person_outline,
  ];
  static const _labels = ['Home', 'Lists', 'Orders', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: SnColors.white,
        border: Border(top: BorderSide(color: SnColors.greenLight)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(4, (i) {
              final active = i == current;
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (onTap != null) {
                      onTap!(i);
                    } else if (i != current) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${_labels[i]} screen is built by a teammate'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 28,
                        decoration: BoxDecoration(
                          color: active ? SnColors.greenLight : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _icons[i],
                          size: 22,
                          color: SnColors.charcoal.withValues(alpha: active ? 1 : 0.6),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _labels[i],
                        style: snText(
                          11,
                          weight: FontWeight.w700,
                          opacity: active ? 1 : 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
