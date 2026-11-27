import 'package:flutter/material.dart';
import '../tokens/app_spacing.dart';
import 'empty_state.dart';
enum _StateKind { loading, empty, error }
class StateView extends StatelessWidget {
  const StateView.loading({super.key, this.message = 'Carregando...'}) : kind = _StateKind.loading, title = '', onRetry = null;
  const StateView.empty({super.key, required this.title, required this.message}) : kind = _StateKind.empty, onRetry = null;
  const StateView.error({super.key, this.title = 'Não foi possível carregar', required this.message, this.onRetry}) : kind = _StateKind.error;
  final _StateKind kind; final String title, message; final VoidCallback? onRetry;
  @override Widget build(BuildContext context) => Center(child: switch(kind) {_StateKind.loading => Column(mainAxisSize: MainAxisSize.min, children: [const CircularProgressIndicator(), const SizedBox(height: AppSpacing.md), Text(message)]), _StateKind.empty => EmptyState(title: title, message: message), _StateKind.error => EmptyState(title: title, message: message, icon: Icons.error_outline, actionLabel: onRetry == null ? null : 'Tentar novamente', onAction: onRetry)});
}
