import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

enum AppButtonVariant { primary, secondary, danger }
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false, this.expanded = true, this.variant = AppButtonVariant.primary});
  const AppButton.secondary({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false, this.expanded = true}) : variant = AppButtonVariant.secondary;
  const AppButton.danger({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false, this.expanded = true}) : variant = AppButtonVariant.danger;
  final String label; final VoidCallback? onPressed; final IconData? icon; final bool isLoading, expanded; final AppButtonVariant variant;
  @override Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;
    final child = isLoading ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [if(icon != null) ...[Icon(icon, size: 18), const SizedBox(width: AppSpacing.xs)], Flexible(child: Text(label, textAlign: TextAlign.center))]);
    final button = switch(variant) {
      AppButtonVariant.primary => FilledButton(onPressed: callback, child: child),
      AppButtonVariant.secondary => OutlinedButton(onPressed: callback, child: child),
      AppButtonVariant.danger => FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white), onPressed: callback, child: child),
    };
    return Semantics(label: isLoading ? '$label, carregando' : null, child: expanded ? SizedBox(width: double.infinity, child: button) : button);
  }
}
