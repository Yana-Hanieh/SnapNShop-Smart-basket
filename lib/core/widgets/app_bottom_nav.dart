import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

/// The app's bottom tab bar: Home, Lists, Orders, Profile.
/// The active tab gets a sage pill behind its icon.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const tabs = [
    (Icons.home_outlined, 'Home'),
    (Icons.format_list_bulleted_rounded, 'Lists'),
    (Icons.receipt_long_outlined, 'Orders'),
    (Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 28,
                          decoration: BoxDecoration(
                            color: i == currentIndex ? AppColors.sage : Colors.transparent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Icon(
                            tabs[i].$1,
                            size: 22,
                            color: i == currentIndex ? AppColors.charcoal : AppColors.placeholder,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tabs[i].$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: i == currentIndex ? AppColors.charcoal : AppColors.placeholder,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
