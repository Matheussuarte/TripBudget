import 'package:flutter/material.dart';
import 'package:tripbudget_design_system/design_system.dart';

class FoundationsScene extends StatelessWidget {
  const FoundationsScene({super.key});
  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.textTheme;
    const colors = <String, Color>{'Primary': AppColors.primary, 'Secondary': AppColors.secondary, 'Background': AppColors.background, 'Success': AppColors.success, 'Warning': AppColors.warning, 'Error': AppColors.error, 'Text Primary': AppColors.textPrimary, 'Text Secondary': AppColors.textSecondary, 'Surface': AppColors.surface, 'Border': AppColors.border, 'Surface Disabled': AppColors.surfaceDisabled, 'Text Disabled': AppColors.textDisabled, 'Primary Tint': AppColors.primaryTint, 'Info': AppColors.info};
    final styles = <String, TextStyle?>{'Headline Large': typography.headlineLarge, 'Headline Medium': typography.headlineMedium, 'Title Large': typography.titleLarge, 'Title Medium': typography.titleMedium, 'Title Small': typography.titleSmall, 'Body Large': typography.bodyLarge, 'Body Medium': typography.bodyMedium, 'Body Small': typography.bodySmall, 'Label Large': typography.labelLarge, 'Label Medium': typography.labelMedium, 'Label Small': typography.labelSmall};
    return AppScaffold(appBar: const TripBudgetAppBar(title: 'Foundations', showBack: true), body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
      const SectionHeader(title: 'Cores'),
      for (final entry in colors.entries) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppSurface(child: Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: entry.value, borderRadius: AppRadius.medium, border: Border.all(color: AppColors.border))), const Gap.md(), Expanded(child: Text('${entry.key}\n#${entry.value.toARGB32().toRadixString(16).substring(2).toUpperCase()}'))]))),
      const SectionHeader(title: 'Tipografia'),
      for (final entry in styles.entries) Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${entry.key} · ${entry.value?.fontSize} sp'), Text('TripBudget', style: entry.value)])),
      const SectionHeader(title: 'Espaçamento'),
      for (final size in [AppSpacing.xxs, AppSpacing.xs, AppSpacing.sm, AppSpacing.md, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxl]) Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs), child: Row(children: [SizedBox(width: 64, child: Text('$size dp')), Container(width: size * 3, height: 12, color: AppColors.primary)])),
      const SectionHeader(title: 'Raios'),
      Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [for (final radius in [AppRadius.sm, AppRadius.md, AppRadius.lg, AppRadius.xl, AppRadius.pill]) Column(children: [Container(width: 56, height: 56, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(radius))), Text('$radius')])]),
    ]));
  }
}
