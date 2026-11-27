import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({required this.success, required this.warning, required this.error, required this.info, required this.muted});
  factory AppSemanticColors.fromPalette() => const AppSemanticColors(success: AppColors.success, warning: AppColors.warning, error: AppColors.error, info: AppColors.info, muted: AppColors.textSecondary);
  final Color success, warning, error, info, muted;
  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? error, Color? info, Color? muted}) => AppSemanticColors(success: success ?? this.success, warning: warning ?? this.warning, error: error ?? this.error, info: info ?? this.info, muted: muted ?? this.muted);
  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) => other == null ? this : AppSemanticColors(success: Color.lerp(success, other.success, t)!, warning: Color.lerp(warning, other.warning, t)!, error: Color.lerp(error, other.error, t)!, info: Color.lerp(info, other.info, t)!, muted: Color.lerp(muted, other.muted, t)!);
}
extension SemanticColorsContext on BuildContext {
  AppSemanticColors get semanticColors => Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.fromPalette();
}
