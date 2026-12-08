import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'field_label.dart';

/// Dropdown with the label above it, styled like [AppTextField].
/// Generic: `<T>` is the type of each option (e.g. an enum).
///
/// Example:
/// ```dart
/// AppDropdownField<FillType>(
///   label: 'Fill type', value: _fillType, items: FillType.values,
///   itemLabel: (t) => t.label, onChanged: (t) => setState(...));
/// ```
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.hint,
    this.prefixIcon,
    this.validator,
    this.isRequired = false,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final IconData? prefixIcon;
  final FormFieldValidator<T>? validator;
  final bool isRequired;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, isRequired: isRequired),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          validator: validator,
          onChanged: enabled ? onChanged : null, // null = disabled
          borderRadius: BorderRadius.circular(14),
          dropdownColor: AppColors.surface,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 22),
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(value: item, child: Text(itemLabel(item))),
          ],
        ),
      ],
    );
  }
}
