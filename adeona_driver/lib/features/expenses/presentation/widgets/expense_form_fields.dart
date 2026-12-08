import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/decimal_input_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/expense_entry.dart';

/// Category, amount and description inputs. The SCREEN owns the values.
class ExpenseFormFields extends StatelessWidget {
  const ExpenseFormFields({
    super.key,
    required this.categories,
    required this.category,
    required this.onCategoryChanged,
    required this.amount,
    required this.description,
    required this.enabled,
  });

  /// The choices, loaded from the server.
  final List<ExpenseCategoryOption> categories;
  final ExpenseCategoryOption? category;
  final ValueChanged<ExpenseCategoryOption?> onCategoryChanged;
  final TextEditingController amount;
  final TextEditingController description;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // Description is required only for "Other", so the office knows what it was.
    final needsDescription = category?.kind == ExpenseCategory.other;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDropdownField<ExpenseCategoryOption>(
          label: 'Category',
          isRequired: true,
          value: category,
          hint: 'Choose a category',
          items: categories,
          itemLabel: (c) => c.name,
          prefixIcon: Icons.category_outlined,
          enabled: enabled,
          onChanged: onCategoryChanged,
          validator: (c) => c == null ? 'Please choose a category' : null,
        ),
        const SizedBox(height: 18),
        AppTextField(
          label: 'Amount (LKR)',
          isRequired: true,
          controller: amount,
          hint: '0.00',
          prefixIcon: Icons.payments_outlined,
          suffixText: 'LKR',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [DecimalInputFormatter()],
          textInputAction: TextInputAction.next,
          validator: (v) => Validators.positiveNumber(v, 'the amount'),
          enabled: enabled,
        ),
        const SizedBox(height: 18),
        AppTextField(
          label: 'Description / purpose',
          isRequired: needsDescription,
          controller: description,
          hint: needsDescription
              ? 'What was this expense for?'
              : 'e.g. Southern Expressway, Kottawa exit',
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          enabled: enabled,
          validator: needsDescription
              ? (v) => Validators.required(v, 'what this expense was for')
              : null,
        ),
      ],
    );
  }
}
