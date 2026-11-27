import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.label, required this.value, required this.onChanged, this.error = false});
  final String label; final bool value, error; final ValueChanged<bool>? onChanged;
  @override Widget build(BuildContext context) => MergeSemantics(child: Row(children: [Checkbox(value: value, onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false), isError: error), Expanded(child: GestureDetector(onTap: onChanged == null ? null : () => onChanged!(!value), child: Text(label, style: TextStyle(color: onChanged == null ? AppColors.textDisabled : error ? AppColors.error : AppColors.textPrimary))))]));
}
