import 'package:flutter/services.dart';

/// Only lets the user type a positive number with up to [decimals] digits
/// after the dot, e.g. "45.25". Letters, "-" and a second "." are blocked.
///
/// Use with: keyboardType: TextInputType.numberWithOptions(decimal: true)
class DecimalInputFormatter extends TextInputFormatter {
  DecimalInputFormatter({this.decimals = 2})
    : _pattern = RegExp('^\\d*\\.?\\d{0,$decimals}\$');

  final int decimals;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Some keyboards type "," as the decimal separator: treat it as "."
    final text = newValue.text.replaceAll(',', '.');
    if (text.isEmpty || _pattern.hasMatch(text)) {
      return newValue.copyWith(text: text);
    }
    return oldValue; // reject the keystroke
  }
}
