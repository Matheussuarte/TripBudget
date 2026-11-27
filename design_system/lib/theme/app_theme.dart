import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_semantic_colors.dart';
abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(primary: AppColors.primary, onPrimary: Colors.white, secondary: AppColors.secondary, surface: AppColors.surface, onSurface: AppColors.textPrimary, onSurfaceVariant: AppColors.textSecondary, outline: AppColors.border, error: AppColors.error, onError: Colors.white);
    const shape = RoundedRectangleBorder(borderRadius: AppRadius.medium);
    const outline = OutlineInputBorder(borderRadius: AppRadius.medium, borderSide: BorderSide(color: AppColors.border));
    return ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: AppColors.background,
      textTheme: AppTypography.textTheme.apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
      extensions: [AppSemanticColors.fromPalette()],
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: shape, minimumSize: const Size(0,48), padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs), disabledBackgroundColor: AppColors.surfaceDisabled, disabledForegroundColor: AppColors.textDisabled)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: shape, minimumSize: const Size(0,48), side: const BorderSide(color: AppColors.primary), disabledForegroundColor: AppColors.textDisabled)),
      inputDecorationTheme: const InputDecorationTheme(filled: true, fillColor: AppColors.surface, border: outline, enabledBorder: outline, disabledBorder: outline, focusedBorder: OutlineInputBorder(borderRadius: AppRadius.medium, borderSide: BorderSide(color: AppColors.primary, width: 2)), errorBorder: OutlineInputBorder(borderRadius: AppRadius.medium, borderSide: BorderSide(color: AppColors.error)), contentPadding: EdgeInsets.all(AppSpacing.sm), hintStyle: TextStyle(color: AppColors.textDisabled)),
      appBarTheme: const AppBarTheme(backgroundColor: AppColors.surface, foregroundColor: AppColors.textPrimary, elevation: 0, scrolledUnderElevation: 0, centerTitle: false),
      dividerTheme: const DividerThemeData(color: AppColors.border),
      navigationBarTheme: const NavigationBarThemeData(backgroundColor: AppColors.surface, indicatorColor: AppColors.primaryTint),
      dialogTheme: const DialogThemeData(backgroundColor: AppColors.surface, shape: RoundedRectangleBorder(borderRadius: AppRadius.large)),
    );
  }
}
