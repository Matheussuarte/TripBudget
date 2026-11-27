import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';

class AppSurface extends StatelessWidget {
  const AppSurface({super.key, required this.child, this.onTap, this.background = AppColors.surface, this.borderColor = AppColors.border, this.padding = const EdgeInsets.all(AppSpacing.md)});
  final Widget child; final VoidCallback? onTap; final Color background, borderColor; final EdgeInsetsGeometry padding;
  @override Widget build(BuildContext context) => Material(color: background, shape: RoundedRectangleBorder(borderRadius: AppRadius.large, side: BorderSide(color: borderColor)), clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)));
}
