import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.label, this.selected = false, this.onSelected, this.icon});
  final String label; final bool selected; final ValueChanged<bool>? onSelected; final IconData? icon;
  @override Widget build(BuildContext context) => ChoiceChip(label: Text(label), avatar: icon == null ? null : Icon(icon, size: 16, color: selected ? AppColors.surface : AppColors.textSecondary), selected: selected, onSelected: onSelected, showCheckmark: false, selectedColor: AppColors.primary, backgroundColor: AppColors.surface, disabledColor: AppColors.surfaceDisabled, labelStyle: TextStyle(color: onSelected == null ? AppColors.textDisabled : selected ? AppColors.surface : AppColors.textSecondary), shape: const StadiumBorder(), side: BorderSide(color: selected ? AppColors.primary : AppColors.border));
}
