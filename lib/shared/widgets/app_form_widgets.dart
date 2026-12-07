import 'package:flutter/material.dart';

import 'package:jamz/core/core.dart';
import 'package:jamz/shared/extensions/context_extensions.dart';
import 'app_text_field.dart';

/// Large money input with the currency symbol in front, e.g. "₹ 30,000".
/// Separators are inserted automatically as the user types.
class AppAmountField extends StatelessWidget {
  const AppAmountField({
    super.key,
    required this.label,
    required this.controller,
    required this.currency,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final AppCurrency currency;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: label,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: [AmountInputFormatter(currency)],
        onChanged: onChanged,
        style: AppTextStyles.amount,
        decoration: InputDecoration(
          hintText: '0',
          hintStyle: AppTextStyles.amount.copyWith(color: AppColors.textHint),
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.r(20),
            vertical: context.r(20),
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: context.r(20), right: context.r(12)),
            child: Text(
              currency.symbol,
              style: AppTextStyles.amount.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(),
        ),
      ),
    );
  }
}

/// Rounded pill that can be selected, e.g. a quick-pick amount.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryLight : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.chip,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: AppRadius.chip),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.r(20),
            vertical: context.r(10),
          ),
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              fontSize: 15,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Labelled dropdown styled like [AppTextField].
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: label,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textPrimary,
          size: context.r(AppSizes.icon),
        ),
        borderRadius: AppRadius.field,
        dropdownColor: AppColors.surface,
        style: AppTextStyles.input.copyWith(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.r(16),
            vertical: context.r(18),
          ),
        ),
        items: [
          for (final T item in items)
            DropdownMenuItem<T>(
              value: item,
              child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (T? selected) {
          if (selected != null) onChanged(selected);
        },
      ),
    );
  }
}
