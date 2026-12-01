import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';
import 'money_text.dart';
import 'app_progress_bar.dart';
class BudgetSummary extends StatelessWidget {
  const BudgetSummary({super.key, required this.budget, required this.spent, required this.balance, required this.percent, this.title = 'Orçamento total', this.tone});
  final num budget, spent, balance; final double percent; final String title; final BudgetTone? tone;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(AppSpacing.md), decoration: const BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.large), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white70)), MoneyText(budget, color: Colors.white, style: Theme.of(context).textTheme.headlineMedium), const Divider(color: Colors.white24), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _Metric(label: 'Total gasto', value: spent)), const SizedBox(width: AppSpacing.sm), Expanded(child: _Metric(label: 'Disponível', value: balance))]), const SizedBox(height: AppSpacing.md), AppProgressBar(percent: percent, tone: tone, inverse: true, showLabel: false, caption: '${percent.toStringAsFixed(0)}% do orçamento utilizado')]));
}
class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value}); final String label; final num value;
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white70)), MoneyText(value, color: Colors.white)]);
}
