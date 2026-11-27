import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({super.key, required this.label, this.hint, this.controller, this.focusNode, this.enabled = true, this.readOnly = false, this.obscureText = false, this.errorText, this.helperText, this.prefixIcon, this.suffix, this.keyboardType, this.onChanged, this.onTap, this.validator, this.maxLines = 1, this.textInputAction});
  final String label; final String? hint, errorText, helperText; final TextEditingController? controller; final FocusNode? focusNode; final bool enabled, readOnly, obscureText; final IconData? prefixIcon; final Widget? suffix; final TextInputType? keyboardType; final ValueChanged<String>? onChanged; final VoidCallback? onTap; final FormFieldValidator<String>? validator; final int maxLines; final TextInputAction? textInputAction;
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: Theme.of(context).textTheme.labelLarge), const SizedBox(height: AppSpacing.xs), TextFormField(controller: controller, focusNode: focusNode, enabled: enabled, readOnly: readOnly, obscureText: obscureText, maxLines: obscureText ? 1 : maxLines, keyboardType: keyboardType, textInputAction: textInputAction, onChanged: onChanged, onTap: onTap, validator: validator, decoration: InputDecoration(hintText: hint, errorText: errorText, helperText: helperText, fillColor: enabled ? AppColors.surface : AppColors.surfaceDisabled, prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20), suffixIcon: suffix))]);
}
