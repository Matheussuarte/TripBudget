import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

class DropdownOption<T> {
  const DropdownOption({required this.value, required this.label, this.icon});
  final T value; final String label; final IconData? icon;
}
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({super.key, required this.label, required this.options, required this.value, required this.onChanged, this.hint = 'Selecione uma opção', this.errorText, this.validator});
  final String label, hint; final List<DropdownOption<T>> options; final T? value; final ValueChanged<T?>? onChanged; final String? errorText; final FormFieldValidator<T>? validator;
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: Theme.of(context).textTheme.labelLarge), const SizedBox(height: AppSpacing.xs), DropdownButtonFormField<T>(key: ValueKey(value), initialValue: options.any((o) => o.value == value) ? value : null, isExpanded: true, decoration: InputDecoration(hintText: hint, errorText: errorText, fillColor: onChanged == null ? AppColors.surfaceDisabled : AppColors.surface), validator: validator, items: options.map((o) => DropdownMenuItem<T>(value: o.value, child: Row(children: [if(o.icon != null) ...[Icon(o.icon, size: 18), const SizedBox(width: AppSpacing.xs)], Expanded(child: Text(o.label, overflow: TextOverflow.ellipsis))]))).toList(), onChanged: onChanged)]);
}
