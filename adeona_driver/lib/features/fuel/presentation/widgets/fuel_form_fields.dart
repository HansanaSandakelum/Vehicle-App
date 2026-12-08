import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/decimal_input_formatter.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/fuel_entry.dart';

/// All text inputs of the Log Fuel form. The SCREEN owns the controllers
/// (so it can read the values on save); this widget only draws them.
class FuelFormFields extends StatelessWidget {
  const FuelFormFields({
    super.key,
    required this.fillType,
    required this.onFillTypeChanged,
    required this.station,
    required this.litres,
    required this.cost,
    required this.tankCapacity,
    required this.enabled,
  });

  final FillType fillType;
  final ValueChanged<FillType> onFillTypeChanged;
  final TextEditingController station;
  final TextEditingController litres;
  final TextEditingController cost;
  final double? tankCapacity;
  final bool enabled;

  String? _validateLitres(String? value) {
    final basic = Validators.positiveNumber(value, 'fuel quantity');
    if (basic != null) return basic;
    final entered = double.parse(value!.trim());
    final cap = tankCapacity;
    if (cap != null && entered > cap) {
      return 'Max ${AppFormat.litres(cap)} (tank capacity)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 18);
    const decimalKeyboard = TextInputType.numberWithOptions(decimal: true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDropdownField<FillType>(
          label: 'Fill type',
          value: fillType,
          items: FillType.values,
          itemLabel: (t) => t.label,
          prefixIcon: Icons.local_gas_station_rounded,
          enabled: enabled,
          onChanged: (t) => onFillTypeChanged(t ?? FillType.openingFill),
        ),
        gap,
        AppTextField(
          label: 'Fuel station name / location',
          controller: station,
          hint: 'e.g. Ceypetco, Kadawatha',
          prefixIcon: Icons.place_outlined,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          enabled: enabled,
        ),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'Quantity (L)',
                isRequired: true,
                controller: litres,
                hint: '0.00',
                suffixText: 'L',
                keyboardType: decimalKeyboard,
                inputFormatters: [DecimalInputFormatter()],
                textInputAction: TextInputAction.next,
                validator: _validateLitres,
                enabled: enabled,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'Total cost (LKR)',
                isRequired: true,
                controller: cost,
                hint: '0.00',
                suffixText: 'LKR',
                keyboardType: decimalKeyboard,
                inputFormatters: [DecimalInputFormatter()],
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.positiveNumber(v, 'total cost'),
                enabled: enabled,
              ),
            ),
          ],
        ),
        _RatePreview(litres: litres, cost: cost),
      ],
    );
  }
}

/// Live "LKR 312.50 per litre" hint under the quantity/cost fields.
/// ListenableBuilder rebuilds only this small part when the user types.
class _RatePreview extends StatelessWidget {
  const _RatePreview({required this.litres, required this.cost});

  final TextEditingController litres;
  final TextEditingController cost;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([litres, cost]),
      builder: (context, _) {
        final l = double.tryParse(litres.text);
        final c = double.tryParse(cost.text);
        if (l == null || c == null || l <= 0 || c <= 0) {
          return const SizedBox(height: 0);
        }
        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: Text(
            'Rate: ${AppFormat.lkr(c / l)} per litre',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}
