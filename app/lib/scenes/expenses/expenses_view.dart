import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/format/formats.dart';
import '../../core/presentation/category_icons.dart';
import '../../core/presentation/load_state.dart';
import '../../data/models/expense.dart';
import 'expenses_view_model.dart';

class ExpensesView extends StatelessWidget {
  const ExpensesView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpensesViewModel>();

    return AppScaffold(
      appBar: const TripBudgetAppBar(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nova despesa',
        onPressed: () => viewModel.openNewExpense(),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Minhas despesas',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Acompanhe seu orçamento e organize seus gastos.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Buscar despesa',
            hint: 'Descrição ou viagem',
            prefixIcon: Icons.search,
            onChanged: viewModel.setQuery,
          ),
          const SizedBox(height: AppSpacing.sm),
          _CategoryFilters(viewModel: viewModel),
          const SizedBox(height: AppSpacing.md),
          switch (viewModel.state) {
            LoadState.loading => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: StateView.loading(message: 'Carregando despesas...'),
            ),
            LoadState.failure => Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: StateView.error(
                message: viewModel.errorMessage ?? '',
                onRetry: () => viewModel.load(),
              ),
            ),
            LoadState.ready => _ExpensesContent(viewModel: viewModel),
          },
        ],
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({required this.viewModel});

  final ExpensesViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          CategoryChip(
            label: 'Todas',
            selected: viewModel.category == null,
            onSelected: (_) => viewModel.selectCategory(null),
          ),
          for (final category in ExpenseCategory.values) ...[
            const SizedBox(width: AppSpacing.xs),
            CategoryChip(
              label: category.label,
              icon: expenseCategoryIcon(category),
              selected: viewModel.category == category,
              onSelected: (_) => viewModel.selectCategory(category),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpensesContent extends StatelessWidget {
  const _ExpensesContent({required this.viewModel});

  final ExpensesViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final summary = viewModel.summary!;
    final expenses = viewModel.expenses;

    if (expenses.isEmpty) {
      return viewModel.hasActiveFilter
          ? const StateView.empty(
              title: 'Nenhuma despesa encontrada',
              message: 'Ajuste a busca ou a categoria.',
            )
          : EmptyState.expenses(onAction: () => viewModel.openNewExpense());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TotalCard(total: summary.totalSpent, count: summary.expenseCount),
        const SizedBox(height: AppSpacing.md),
        ..._groupedByDate(context, expenses),
      ],
    );
  }

  List<Widget> _groupedByDate(BuildContext context, List<Expense> expenses) {
    final widgets = <Widget>[];
    DateTime? currentDate;
    for (final expense in expenses) {
      if (currentDate != expense.date) {
        currentDate = expense.date;
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xs,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              formatLongDate(expense.date),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        );
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: ExpenseCard(
            description: expense.description,
            category: expense.tripName,
            dateLabel: expense.category.label,
            amount: expense.amount,
            icon: expenseCategoryIcon(expense.category),
            onTap: () => viewModel.openExpense(expense.id),
          ),
        ),
      );
    }
    return widgets;
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.count});

  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.large,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total de despesas',
                  style: TextStyle(color: Colors.white70),
                ),
                MoneyText(
                  total,
                  color: Colors.white,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          Text(
            '$count ${count == 1 ? 'despesa' : 'despesas'}',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
