import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/format/formats.dart';
import '../../core/presentation/budget_tone.dart';
import '../../core/presentation/category_icons.dart';
import '../../core/presentation/load_state.dart';
import '../../data/models/expense.dart';
import '../../data/models/trip.dart';
import 'trip_details_view_model.dart';

enum _TripMenuAction { edit, delete }

class TripDetailsView extends StatelessWidget {
  const TripDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TripDetailsViewModel>();

    // Voltar (botão ou gesto do sistema) passa pelo ViewModel para devolver se houve alteração.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          viewModel.close();
        }
      },
      child: AppScaffold(
        appBar: TripBudgetAppBar(
          title: 'Detalhes da viagem',
          showBack: true,
          onBack: viewModel.close,
          actions: [
            PopupMenuButton<_TripMenuAction>(
              tooltip: 'Opções da viagem',
              onSelected: (action) => _onMenuSelected(context, action),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _TripMenuAction.edit,
                  child: Text('Editar viagem'),
                ),
                PopupMenuItem(
                  value: _TripMenuAction.delete,
                  child: Text('Excluir viagem'),
                ),
              ],
            ),
          ],
        ),
        body: switch (viewModel.state) {
          LoadState.loading => const StateView.loading(
            message: 'Carregando viagem...',
          ),
          LoadState.failure => StateView.error(
            message: viewModel.errorMessage ?? '',
            onRetry: () => viewModel.load(),
          ),
          LoadState.ready => _TripDetailsContent(viewModel: viewModel),
        },
      ),
    );
  }

  Future<void> _onMenuSelected(
    BuildContext context,
    _TripMenuAction action,
  ) async {
    final viewModel = context.read<TripDetailsViewModel>();
    switch (action) {
      case _TripMenuAction.edit:
        await viewModel.editTrip();
      case _TripMenuAction.delete:
        final confirmed = await AppModal.show(
          context,
          title: 'Excluir viagem',
          message: 'Excluir esta viagem também remove todas as suas despesas. Esta ação não pode ser desfeita.',
          variant: ModalVariant.danger,
          confirmLabel: 'Excluir',
        );
        if (confirmed == true) {
          await viewModel.deleteTrip();
          final error = viewModel.errorMessage;
          if (error != null && context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error)));
          }
        }
    }
  }
}

class _TripDetailsContent extends StatelessWidget {
  const _TripDetailsContent({required this.viewModel});

  final TripDetailsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final trip = viewModel.trip!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _TripHeader(trip: trip),
        const SizedBox(height: AppSpacing.md),
        BudgetSummary(
          budget: trip.budget,
          spent: trip.totalSpent,
          balance: trip.available,
          percent: trip.usedPercentage,
          tone: budgetToneFor(budget: trip.budget, spent: trip.totalSpent),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Nova despesa',
          icon: Icons.add,
          onPressed: () => viewModel.addExpense(),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: Text(
                'Despesas da viagem',
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              'Total: ${viewModel.expenses.length} despesas',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _CategoryFilters(viewModel: viewModel),
        const SizedBox(height: AppSpacing.sm),
        if (viewModel.expenses.isEmpty)
          viewModel.hasActiveFilter
              ? const StateView.empty(
                  title: 'Nenhuma despesa nesta categoria',
                  message: 'Escolha outra categoria ou todas as despesas.',
                )
              : EmptyState.expenses(onAction: () => viewModel.addExpense())
        else
          for (final expense in viewModel.expenses) ...[
            _ExpenseItem(
              expense: expense,
              onTap: () => viewModel.openExpense(expense.id),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _TripHeader extends StatelessWidget {
  const _TripHeader({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primaryTint,
          child: Icon(
            tripCategoryIcon(trip.category),
            color: AppColors.primary,
            size: 28,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trip.name, style: Theme.of(context).textTheme.titleLarge),
              Text(
                trip.destination,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              Text(
                formatPeriod(trip.startDate, trip.endDate),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({required this.viewModel});

  final TripDetailsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          CategoryChip(
            label: 'Todas',
            selected: viewModel.categoryFilter == null,
            onSelected: (_) => viewModel.selectCategory(null),
          ),
          for (final category in ExpenseCategory.values) ...[
            const SizedBox(width: AppSpacing.xs),
            CategoryChip(
              label: category.label,
              icon: expenseCategoryIcon(category),
              selected: viewModel.categoryFilter == category,
              onSelected: (_) => viewModel.selectCategory(category),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpenseItem extends StatelessWidget {
  const _ExpenseItem({required this.expense, required this.onTap});

  final Expense expense;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpenseCard(
      description: expense.description,
      category: expense.category.label,
      dateLabel: formatShortDate(expense.date),
      amount: expense.amount,
      icon: expenseCategoryIcon(expense.category),
      onTap: onTap,
    );
  }
}
