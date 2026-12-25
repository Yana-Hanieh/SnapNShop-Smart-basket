import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../preferences_style.dart';

/// Text field with an "Add" button, for an entry that is not offered as a chip.
class AddEntryField extends StatefulWidget {
  const AddEntryField({
    super.key,
    required this.hint,
    required this.color,
    required this.onAdded,
  });

  final String hint;

  /// Fill of the button.
  final Color color;

  /// Called with the trimmed text, which is never empty.
  final ValueChanged<String> onAdded;

  @override
  State<AddEntryField> createState() => _AddEntryFieldState();
}

class _AddEntryFieldState extends State<AddEntryField> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final entry = _text.text.trim();
    _text.clear();
    if (entry.isNotEmpty) widget.onAdded(entry);
    // Ready for the next entry, or for the one that was missing.
    _focus.requestFocus();
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            focusNode: _focus,
            onSubmitted: (_) => _add(),
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(40)],
            style: PreferencesText.field,
            cursorColor: PreferencesColors.control,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: PreferencesText.fieldHint,
              hintMaxLines: 1,
              filled: true,
              fillColor: PreferencesColors.chip,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 16,
              ),
              enabledBorder: _border(PreferencesColors.brand),
              focusedBorder: _border(PreferencesColors.control),
            ),
          ),
        ),
        Semantics(
          button: true,
          child: Material(
            color: widget.color,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _add,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text('Add', style: PreferencesText.control),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
