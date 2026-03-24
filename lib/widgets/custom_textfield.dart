import 'package:flutter/material.dart';
import '../core/theme/app_spacing.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText  = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.maxLines      = 1,
    this.maxLength,
    this.enabled       = true,
    this.readOnly      = false,
    this.onTap,
    this.autofocus     = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller:          controller,
      obscureText:         obscureText,
      keyboardType:        keyboardType,
      validator:           validator,
      onChanged:           onChanged,
      onFieldSubmitted:    onSubmitted,
      maxLines:            maxLines,
      maxLength:           maxLength,
      enabled:             enabled,
      readOnly:            readOnly,
      onTap:               onTap,
      autofocus:           autofocus,
      textCapitalization:  textCapitalization,
      decoration: InputDecoration(
        labelText:  label,
        hintText:   hint,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

// ── Amount Field with currency prefix ──────────────────
class AmountTextField extends StatelessWidget {
  const AmountTextField({
    super.key,
    required this.controller,
    this.label    = 'Amount',
    this.currency = '₹',
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String currency;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller:  controller,
      label:       label,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      prefixIcon:  Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child:   Text(
          currency,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      validator: validator ?? (v) {
        if (v == null || v.isEmpty) return 'Required';
        if (double.tryParse(v) == null) return 'Enter a valid amount';
        return null;
      },
    );
  }
}
