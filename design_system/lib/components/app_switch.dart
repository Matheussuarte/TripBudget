import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.label, required this.value, required this.onChanged, this.error = false});
  final String label; final bool value, error; final ValueChanged<bool>? onChanged;
  @override Widget build(BuildContext context) => MergeSemantics(child: Row(children: [Switch(value: value, onChanged: onChanged), Expanded(child: GestureDetector(onTap: onChanged == null ? null : () => onChanged!(!value), child: Text(label, style: TextStyle(color: onChanged == null ? AppColors.textDisabled : error ? AppColors.error : AppColors.textPrimary))))]));
}
