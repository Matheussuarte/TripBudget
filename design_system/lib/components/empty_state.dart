import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'app_button.dart';
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message, this.icon = Icons.inbox_outlined, this.actionLabel, this.onAction});
  const EmptyState.trips({super.key, this.onAction}) : title = 'Nenhuma viagem cadastrada', message = 'Cadastre sua primeira viagem e comece a planejar seu orçamento.', icon = Icons.flight_outlined, actionLabel = 'Nova viagem';
  const EmptyState.expenses({super.key, this.onAction}) : title = 'Nenhuma despesa registrada', message = 'Registre sua primeira despesa para acompanhar seus gastos.', icon = Icons.account_balance_wallet_outlined, actionLabel = 'Nova despesa';
  final String title, message; final IconData icon; final String? actionLabel; final VoidCallback? onAction;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Column(mainAxisSize: MainAxisSize.min, children: [CircleAvatar(radius: 28, backgroundColor: AppColors.primaryTint, child: Icon(icon, color: AppColors.primary, size: 30)), const SizedBox(height: AppSpacing.md), Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: AppSpacing.xs), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)), if(actionLabel != null) ...[const SizedBox(height: AppSpacing.md), AppButton(label: actionLabel!, onPressed: onAction, icon: Icons.add)]]));
}
