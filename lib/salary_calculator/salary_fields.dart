import '/components/clero_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Whether a base salary or vacation entitlement can be used to calculate the
/// earnings. Both are saved as text, and 0 counts as not filled in.
bool isSalaryValueFilledIn(String? value) =>
    (double.tryParse(value ?? '') ?? 0.0) > 0.0;

class BaseSalaryField extends StatelessWidget {
  const BaseSalaryField({
    super.key,
    this.label = 'Base Salary',
    required this.controller,
    required this.focusNode,
    this.autofocus = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => CleroTextField(
        label: label,
        hint: '4021',
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        onChanged: onChanged,
        textInputAction: TextInputAction.done,
        keyboardType: TextInputType.number,
        maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      );
}

class VacationEntitlementField extends StatelessWidget {
  const VacationEntitlementField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.autofocus = false,
    this.onChanged,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => CleroTextField(
        label: 'Vacation Entitlement in %',
        hint: '12.00',
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        onChanged: onChanged,
        textInputAction: TextInputAction.done,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: const [PercentageInputFormatter()],
      );
}

/// Accepts percentages such as "8.33" and "12.00". A comma becomes a point,
/// and the point is added after two digits when it is left out.
class PercentageInputFormatter extends TextInputFormatter {
  const PercentageInputFormatter();

  static final _percentage = RegExp(r'^\d{0,2}(\.\d{0,2})?$');
  static final _withoutPoint = RegExp(r'^\d{3,4}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(',', '.');
    if (_withoutPoint.hasMatch(text)) {
      text = '${text.substring(0, 2)}.${text.substring(2)}';
    }
    if (!_percentage.hasMatch(text)) {
      return oldValue;
    }
    // Keeps the cursor at the same distance from the end.
    final fromEnd = newValue.text.length - newValue.selection.end;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: (text.length - fromEnd).clamp(0, text.length),
      ),
    );
  }
}
