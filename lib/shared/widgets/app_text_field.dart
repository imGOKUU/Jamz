import 'package:flutter/material.dart';

import 'package:jamz/core/core.dart';
import 'package:jamz/shared/extensions/context_extensions.dart';

/// Labelled text field. Border, fill and corners come from [AppTheme].
///
/// Set [isPassword] to get obscured text with a show/hide eye toggle.
/// [labelTrailing] sits on the right of the label row (e.g. "Forgot password?").
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.labelTrailing,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;

  /// Shown in red under the field; null hides it.
  final String? errorText;
  final Widget? labelTrailing;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: widget.label,
      trailing: widget.labelTrailing,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: AppTextStyles.input.copyWith(
          letterSpacing: _obscure ? 2 : 0,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          errorText: widget.errorText,
          errorMaxLines: 2,
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.r(16),
            vertical: context.r(18),
          ),
          suffixIcon: widget.isPassword
              ? Padding(
                  padding: EdgeInsets.only(right: context.r(4)),
                  child: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textSecondary,
                      size: context.r(AppSizes.icon),
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// Bold label above any form input, with an optional widget on the right.
class AppLabeledField extends StatelessWidget {
  const AppLabeledField({
    super.key,
    required this.label,
    required this.child,
    this.trailing,
  });

  final String label;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyles.label)),
            if (trailing != null) trailing!,
          ],
        ),
        context.vGap(8),
        child,
      ],
    );
  }
}
