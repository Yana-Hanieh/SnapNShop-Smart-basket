import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/product.dart';

import '../product_management_style.dart';
import 'icon_tile_button.dart';

/// Opens the "Add Product" sheet, or "Edit Product" when [product] is given.
/// Returns the saved product, or null when the sheet was closed without saving.
/// [usedSkus] are the SKUs of the other products, in upper case.
Future<Product?> showProductSheet(
  BuildContext context, {
  required List<String> categories,
  required Set<String> usedSkus,
  Product? product,
}) => showModalBottomSheet<Product>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: ProductColors.sheet,
  barrierColor: ProductColors.scrim,
  elevation: 0,
  clipBehavior: Clip.antiAlias,
  constraints: const BoxConstraints(maxWidth: 660),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (_) => _ProductSheet(
    categories: categories,
    usedSkus: usedSkus,
    product: product,
  ),
);

class _ProductSheet extends StatefulWidget {
  const _ProductSheet({
    required this.categories,
    required this.usedSkus,
    this.product,
  });

  final List<String> categories;
  final Set<String> usedSkus;
  final Product? product;

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _sku = TextEditingController(text: widget.product?.sku);
  late final _price = TextEditingController(
    // Whole prices without decimals, as in the design: 22, but 2.49.
    text: widget.product?.price.toStringAsFixed(2).replaceFirst('.00', ''),
  );
  late final _quantity = TextEditingController(
    text: widget.product?.quantity.toString(),
  );
  late String? _category = widget.product?.category;

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _price.dispose();
    _quantity.dispose();
    super.dispose();
  }

  /// Some keyboards only offer a comma as the decimal sign.
  static double? _parsePrice(String text) =>
      double.tryParse(text.replaceAll(',', '.'));

  String? _checkSku(String? text) {
    final sku = text!.trim().toUpperCase();
    if (sku.isEmpty) return 'Enter a SKU';
    if (widget.usedSkus.contains(sku)) return 'Already in use';
    return null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final quantity = int.parse(_quantity.text);
    final status = StockStatus.forQuantity(quantity);
    final edited = widget.product;
    Navigator.of(context).pop(
      Product(
        sku: _sku.text.trim().toUpperCase(),
        name: _name.text.trim(),
        category: _category!,
        price: _parsePrice(_price.text)!,
        status: status,
        quantity: quantity,
        accuracy: edited?.accuracy,
        icon: edited?.icon ?? 'assets/icons/box_dark.svg',
        tileColor:
            edited?.tileColor ??
            switch (status) {
              StockStatus.inStock => AppColors.pistachio,
              StockStatus.lowStock => AppColors.butter,
              StockStatus.outOfStock => AppColors.lavender,
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final edited = widget.product;
    final height = edited == null ? 484 : 476;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        child: Container(
          // The design's height, given up as the keyboard needs the room.
          constraints: BoxConstraints(minHeight: max(0, height - keyboard)),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            max(28, MediaQuery.paddingOf(context).bottom),
          ),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 5,
                    decoration: BoxDecoration(
                      color: ProductColors.sheetAccent,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        edited == null ? 'Add Product' : 'Edit Product',
                        style: ProductText.sheetTitle,
                      ),
                    ),
                    IconTileButton(
                      tooltip: 'Close',
                      icon: 'assets/icons/close.svg',
                      color: ProductColors.closeButton,
                      size: const Size.square(36),
                      radius: 18,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _TextField(
                  label: 'Product Name',
                  hint: 'Enter product name',
                  controller: _name,
                  capitalization: TextCapitalization.words,
                  validator: (text) =>
                      text!.trim().isEmpty ? 'Enter a name' : null,
                ),
                const SizedBox(height: 16),
                _FieldPair(
                  _TextField(
                    label: 'SKU Code',
                    hint: 'e.g. PST-105',
                    controller: _sku,
                    capitalization: TextCapitalization.characters,
                    validator: _checkSku,
                  ),
                  _Labelled(
                    label: 'Category',
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _category,
                      hint: Text('Select', style: ProductText.fieldHint),
                      style: ProductText.fieldText,
                      icon: SvgPicture.asset('assets/icons/select_chevron.svg'),
                      iconSize: 16,
                      dropdownColor: ProductColors.sheet,
                      borderRadius: BorderRadius.circular(16),
                      // A dropdown is at least 24 high inside, so 44 in total.
                      decoration: _inputDecoration(verticalPadding: 10),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) =>
                          value == null ? 'Choose a category' : null,
                      onChanged: (value) => _category = value,
                      items: [
                        for (final category in {
                          ...widget.categories,
                          // The product may be in a category no longer offered.
                          ?edited?.category,
                        })
                          DropdownMenuItem(
                            value: category,
                            child: Text(
                              category,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _FieldPair(
                  _TextField(
                    label: r'Unit Price ($)',
                    hint: '0.00',
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    formatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d{0,6}([.,]\d{0,2})?'),
                      ),
                    ],
                    validator: (text) =>
                        (_parsePrice(text!) ?? 0) > 0 ? null : 'Enter a price',
                  ),
                  _TextField(
                    label: 'Stock Quantity',
                    hint: '0',
                    controller: _quantity,
                    keyboardType: TextInputType.number,
                    action: TextInputAction.done,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    validator: (text) =>
                        text!.isEmpty ? 'Enter a quantity' : null,
                  ),
                ),
                const SizedBox(height: 20),
                _FieldPair(
                  _SheetButton(
                    label: 'Cancel',
                    color: ProductColors.sheetAccent,
                    textColor: ProductColors.sheetInk,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  _SheetButton(
                    label: 'Save Product',
                    color: ProductColors.primaryButton,
                    textColor: ProductColors.sheet,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Filled, rounded input. The border only shows for focus and errors.
InputDecoration _inputDecoration({
  String? hint,
  double verticalPadding = 13.5,
}) {
  OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: side,
  );
  const focus = BorderSide(color: ProductColors.primaryButton);
  const error = BorderSide(color: ProductColors.error);
  return InputDecoration(
    hintText: hint,
    hintStyle: ProductText.fieldHint,
    errorStyle: ProductText.fieldError,
    errorMaxLines: 2,
    filled: true,
    fillColor: ProductColors.input,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(
      horizontal: 14,
      vertical: verticalPadding,
    ),
    border: border(BorderSide.none),
    enabledBorder: border(BorderSide.none),
    focusedBorder: border(focus),
    errorBorder: border(error),
    focusedErrorBorder: border(error),
  );
}

/// Two equally wide widgets next to each other.
class _FieldPair extends StatelessWidget {
  const _FieldPair(this.left, this.right);

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }
}

/// Small label above an input.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(label, style: ProductText.fieldLabel)),
        const SizedBox(height: 6),
        Semantics(label: label, child: child),
      ],
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    this.action = TextInputAction.next,
    this.formatters,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final TextInputAction action;
  final List<TextInputFormatter>? formatters;

  @override
  Widget build(BuildContext context) {
    return _Labelled(
      label: label,
      child: TextFormField(
        controller: controller,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        textInputAction: action,
        inputFormatters: formatters,
        style: ProductText.fieldText,
        cursorColor: ProductColors.primaryButton,
        decoration: _inputDecoration(hint: hint),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Center(
              heightFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: ProductText.button.copyWith(color: textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
