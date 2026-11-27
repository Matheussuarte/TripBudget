import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';
import 'app_surface.dart';
import 'money_text.dart';
enum ExpenseCardVariant { normal, selected, success, warning, error, disabled }
class ExpenseCard extends StatelessWidget {
  const ExpenseCard({super.key, required this.description, required this.category, required this.dateLabel, required this.amount, this.icon = Icons.receipt_long_outlined, this.variant = ExpenseCardVariant.normal, this.onTap, this.trailing});
  final String description, category, dateLabel; final num amount; final IconData icon; final ExpenseCardVariant variant; final VoidCallback? onTap; final Widget? trailing;
  @override Widget build(BuildContext context) {
    final color = switch(variant) {ExpenseCardVariant.normal || ExpenseCardVariant.selected => AppColors.primary, ExpenseCardVariant.success => AppColors.success, ExpenseCardVariant.warning => AppColors.warning, ExpenseCardVariant.error => AppColors.error, ExpenseCardVariant.disabled => AppColors.textDisabled};
    final disabled = variant == ExpenseCardVariant.disabled;
    return AppSurface(borderColor: variant == ExpenseCardVariant.normal || disabled ? AppColors.border : color, background: disabled ? AppColors.surfaceDisabled : variant == ExpenseCardVariant.warning || variant == ExpenseCardVariant.error ? Color.alphaBlend(color.withValues(alpha: .08), AppColors.surface) : AppColors.surface, onTap: disabled ? null : onTap, child: Row(children: [Container(padding: const EdgeInsets.all(AppSpacing.xs), decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: AppRadius.medium), child: Icon(icon, color: color)), const SizedBox(width: AppSpacing.sm), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(description, style: TextStyle(fontWeight: FontWeight.w600, color: disabled ? AppColors.textDisabled : AppColors.textPrimary)), Text('$category · $dateLabel', style: TextStyle(fontSize: 12, color: disabled ? AppColors.textDisabled : AppColors.textSecondary))])), const SizedBox(width: AppSpacing.xs), MoneyText(amount, color: disabled ? AppColors.textDisabled : AppColors.textPrimary), if(trailing != null && !disabled) trailing!]));
  }
}
