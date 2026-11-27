import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

class AppRadioButton<T> extends StatelessWidget {
  const AppRadioButton({super.key, required this.label, required this.value, required this.groupValue, required this.onChanged, this.error = false});
  final String label; final T value; final T? groupValue; final ValueChanged<T?>? onChanged; final bool error;
  @override Widget build(BuildContext context) => RadioListTile<T>(contentPadding: EdgeInsets.zero, title: Text(label), value: value, groupValue: groupValue, onChanged: onChanged, fillColor: error ? const WidgetStatePropertyAll(AppColors.error) : null);
}
