import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'app_surface.dart';
import 'app_button.dart';
import 'app_progress_bar.dart';
import 'money_text.dart';
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.title, required this.destination, required this.budget, required this.spent, required this.percent, this.period, this.icon = Icons.flight_outlined, this.onPressed, this.statusLabel, this.showButton = true, this.tone});
  final String title, destination; final String? period, statusLabel; final num budget, spent; final double percent; final IconData icon; final VoidCallback? onPressed; final bool showButton; final BudgetTone? tone;
  @override Widget build(BuildContext context) => AppSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [InkWell(onTap: onPressed, child: Row(children: [CircleAvatar(backgroundColor: AppColors.primaryTint, child: Icon(icon, color: AppColors.primary)), const SizedBox(width: AppSpacing.sm), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium), Text(destination, style: const TextStyle(color: AppColors.textSecondary)), if(period != null) Text(period!, style: Theme.of(context).textTheme.bodySmall), if(statusLabel != null) Text(statusLabel!, style: Theme.of(context).textTheme.bodySmall)])), if(onPressed != null) const Icon(Icons.chevron_right)])), const SizedBox(height: AppSpacing.sm), AppProgressBar(percent: percent, tone: tone, caption: formatMoney(spent), trailingCaption: formatMoney(budget)), if(showButton) ...[const SizedBox(height: AppSpacing.sm), AppButton.secondary(label: 'Ver detalhes', onPressed: onPressed)]]));
}
