import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';

enum AlertVariant { success, warning, error, info }
class AppAlert extends StatelessWidget {
  const AppAlert({super.key, required this.title, required this.message, this.variant = AlertVariant.info, this.onDismiss});
  final String title, message; final AlertVariant variant; final VoidCallback? onDismiss;
  @override Widget build(BuildContext context) {
    final (color, icon) = switch(variant) {AlertVariant.success => (AppColors.success, Icons.check_circle_outline), AlertVariant.warning => (AppColors.warning, Icons.warning_amber_rounded), AlertVariant.error => (AppColors.error, Icons.error_outline), AlertVariant.info => (AppColors.info, Icons.info_outline)};
    return Container(padding: const EdgeInsets.all(AppSpacing.sm), decoration: BoxDecoration(color: Color.alphaBlend(color.withValues(alpha: .09), AppColors.surface), border: Border.all(color: color), borderRadius: AppRadius.medium), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 20), const SizedBox(width: AppSpacing.xs), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleSmall), Text(message)])), if(onDismiss != null) IconButton(onPressed: onDismiss, tooltip: 'Fechar', icon: const Icon(Icons.close))]));
  }
}
