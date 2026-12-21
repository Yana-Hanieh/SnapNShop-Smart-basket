import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

/// White rounded search box: "Search an item or receipt no."
class OrderSearchField extends StatelessWidget {
  const OrderSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.line),
    );
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: 'Search an item or receipt no.',
        hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.placeholder),
        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.pistachio, width: 1.5)),
      ),
    );
  }
}
