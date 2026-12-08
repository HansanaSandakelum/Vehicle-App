/// Reusable form validators. A validator returns an error MESSAGE when the
/// value is wrong, or null when it is OK (that's how Flutter forms work).
class Validators {
  Validators._();

  /// "Please enter your password"
  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return 'Please enter $fieldName';
    return null;
  }

  /// A number greater than 0, optionally not more than [max].
  static String? positiveNumber(
    String? value,
    String fieldName, {
    double? max,
  }) {
    final empty = required(value, fieldName);
    if (empty != null) return empty;
    final number = double.tryParse(value!.trim().replaceAll(',', ''));
    if (number == null) return 'Enter a valid number';
    if (number <= 0) return '${_cap(fieldName)} must be more than 0';
    if (max != null && number > max) {
      return '${_cap(fieldName)} cannot be more than $max';
    }
    return null;
  }

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
