import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';

enum BudgetTone { normal, warning, error }
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.percent, this.label = 'Orçamento utilizado', this.caption, this.trailingCaption, this.inverse = false, this.showLabel = true, this.tone});
  final double percent; final String label; final String? caption, trailingCaption; final bool inverse, showLabel;
  /// Tom decidido pela regra de negócio (RN17). Sem valor, deduz do percentual.
  final BudgetTone? tone;
  static BudgetTone toneFor(double percent) => percent >= 100 ? BudgetTone.error : percent >= 80 ? BudgetTone.warning : BudgetTone.normal;
  @override Widget build(BuildContext context) {
    final color = switch(tone ?? toneFor(percent)) {BudgetTone.normal => inverse ? Colors.white : AppColors.primary, BudgetTone.warning => AppColors.warning, BudgetTone.error => AppColors.error};
    final textColor = inverse ? Colors.white : AppColors.textSecondary;
    final safe = percent.isFinite ? percent : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [if(showLabel) ...[Row(children: [Expanded(child: Text(label, style: TextStyle(color: inverse ? Colors.white : AppColors.textPrimary))), Text('${safe.toStringAsFixed(0)}%', style: TextStyle(color: textColor))]), const SizedBox(height: AppSpacing.xs)], Semantics(label: label, value: '${safe.toStringAsFixed(0)}%', child: ClipRRect(borderRadius: AppRadius.medium, child: LinearProgressIndicator(value: (safe/100).clamp(0.0,1.0).toDouble(), minHeight: 8, color: color, backgroundColor: inverse ? Colors.white24 : AppColors.surfaceDisabled))), if(caption != null || trailingCaption != null) ...[const SizedBox(height: AppSpacing.xxs), Row(children: [Expanded(child: Text(caption ?? '', style: TextStyle(fontSize: 12, color: textColor))), if(trailingCaption != null) Text(trailingCaption!, style: TextStyle(fontSize: 12, color: textColor))])]]);
  }
}
