import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:snapnshop/models/payment_method.dart';
import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/buttons.dart';

/// Opens the "Add card" bottom sheet. Returns the new card, or null if closed.
Future<PaymentMethod?> showAddCardSheet(BuildContext context) {
  return showModalBottomSheet<PaymentMethod>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    barrierColor: const Color(0x731D1E19),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const AddCardSheet(),
  );
}

class AddCardSheet extends StatefulWidget {
  const AddCardSheet({super.key});

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _name = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _saveCard = true;

  @override
  void initState() {
    super.initState();
    // Rebuild so the card preview updates while typing.
    for (final c in [_number, _name, _expiry]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_number, _name, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _digits => _number.text.replaceAll(' ', '');
  bool get _isMastercard => _digits.startsWith('5') || _digits.startsWith('2');

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final last4 = _digits.substring(_digits.length - 4);
    Navigator.of(context).pop(
      PaymentMethod(
        brand: _isMastercard ? PaymentBrand.mastercard : PaymentBrand.visa,
        title: '${_isMastercard ? 'Mastercard' : 'Visa'} •••• $last4',
        subtitle: 'Expires ${_expiry.text}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Push the sheet up above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(color: AppColors.dashed, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Add card', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                    ),
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 16, color: AppColors.charcoal),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _CardPreview(
                  number: _number.text,
                  holder: _name.text,
                  expiry: _expiry.text,
                  brand: _isMastercard ? 'MC' : 'VISA',
                ),
                const SizedBox(height: 16),
                _Field(
                  label: 'Card number',
                  controller: _number,
                  hint: '1234 5678 9012 3456',
                  keyboardType: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly, _CardNumberFormatter()],
                  validator: (v) => (v ?? '').replaceAll(' ', '').length == 16 ? null : 'Enter all 16 digits',
                ),
                _Field(
                  label: 'Name on card',
                  controller: _name,
                  hint: 'Full name',
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the name on the card' : null,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Field(
                        label: 'Expiry',
                        controller: _expiry,
                        hint: 'MM / YY',
                        keyboardType: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.digitsOnly, _ExpiryFormatter()],
                        validator: _validateExpiry,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Field(
                        label: 'CVV',
                        controller: _cvv,
                        hint: '•••',
                        obscure: true,
                        keyboardType: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                        validator: (v) => (v ?? '').length == 3 ? null : '3 digits',
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => setState(() => _saveCard = !_saveCard),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: _saveCard ? AppColors.pistachio : AppColors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _saveCard ? AppColors.pistachio : AppColors.radioOff, width: 2),
                          ),
                          child: _saveCard ? const Icon(Icons.check, size: 14, color: AppColors.charcoal) : null,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Save card for next time',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(label: 'Add card', onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _validateExpiry(String? v) {
    final parts = (v ?? '').split('/');
    if (parts.length != 2 || parts[1].length != 2) return 'MM/YY';
    final month = int.tryParse(parts[0]) ?? 0;
    return month >= 1 && month <= 12 ? null : 'Bad month';
  }
}

/// Dark card that mirrors what the user types.
class _CardPreview extends StatelessWidget {
  const _CardPreview({required this.number, required this.holder, required this.expiry, required this.brand});

  final String number;
  final String holder;
  final String expiry;
  final String brand;

  @override
  Widget build(BuildContext context) {
    final digits = number.replaceAll(' ', '');
    final padded = digits.padRight(16, '•');
    final shown = [for (var i = 0; i < 16; i += 4) padded.substring(i, i + 4)].join(' ');
    const light = TextStyle(color: AppColors.background);
    return Container(
      height: 176,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3E4235), AppColors.charcoal],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.pistachio.withValues(alpha: 0.18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 26,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(colors: [Color(0xFFFFE7B0), AppColors.butter]),
                  ),
                ),
                const Spacer(),
                Text(shown, style: light.copyWith(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: 2)),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _label('Card holder', holder.isEmpty ? 'YOUR NAME' : holder.toUpperCase()),
                    const SizedBox(width: 28),
                    _label('Expires', expiry.isEmpty ? 'MM/YY' : expiry),
                    const Spacer(),
                    Text(
                      brand,
                      style: light.copyWith(fontSize: 20, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.background.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.background),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.formatters,
    this.validator,
    this.obscure = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final FormFieldValidator<String>? validator;
  final bool obscure;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: formatters,
            validator: validator,
            obscureText: obscure,
            textCapitalization: textCapitalization,
            cursorColor: AppColors.charcoal,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.charcoal),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.placeholder),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              enabledBorder: border(AppColors.inputBorder),
              focusedBorder: border(AppColors.pistachio, 2),
              errorBorder: border(const Color(0xFFD0705B)),
              focusedErrorBorder: border(const Color(0xFFD0705B), 2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Adds a space after every 4 digits, max 16 digits.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text;
    if (digits.length > 16) digits = digits.substring(0, 16);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Turns "0829" into "08/29".
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text;
    if (digits.length > 4) digits = digits.substring(0, 4);
    final text = digits.length > 2 ? '${digits.substring(0, 2)}/${digits.substring(2)}' : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
