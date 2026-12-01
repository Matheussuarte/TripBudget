import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/format/formats.dart';
import '../../core/presentation/budget_tone.dart';
import '../../core/presentation/category_icons.dart';
import '../../core/presentation/load_state.dart';
import 'home_view_model.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();

    return AppScaffold(
      appBar: TripBudgetAppBar(
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: viewModel.loggingOut ? null : () => viewModel.logout(),
          ),
        ],
      ),
      body: switch (viewModel.state) {
        LoadState.loading => const StateView.loading(message: 'Carregando...'),
        LoadState.failure => StateView.error(
          message: viewModel.errorMessage ?? '',
          onRetry: () => viewModel.load(),
        ),
        LoadState.ready => _HomeContent(viewModel: viewModel),
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final summary = viewModel.summary!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'Planeje sua próxima viagem',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text(
          'Acompanhe seu orçamento e organize seus gastos.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        BudgetSummary(
          budget: summary.totalBudget,
          spent: summary.totalSpent,
          balance: summary.available,
          percent: summary.usedPercentage,
          tone: budgetToneFor(
            budget: summary.totalBudget,
            spent: summary.totalSpent,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Nova viagem',
          icon: Icons.add,
          onPressed: () => viewModel.openNewTrip(),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (!viewModel.hasTrips)
          EmptyState.trips(onAction: () => viewModel.openNewTrip())
        else ...[
          SectionHeader(
            title: 'Minhas viagens',
            actionLabel: 'Ver todas',
            onAction: viewModel.openAllTrips,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final trip in viewModel.recentTrips) ...[
            TripCard(
              title: trip.name,
              destination: trip.destination,
              budget: trip.budget,
              spent: trip.totalSpent,
              percent: trip.usedPercentage,
              tone: budgetToneFor(budget: trip.budget, spent: trip.totalSpent),
              period: formatPeriod(trip.startDate, trip.endDate),
              icon: tripCategoryIcon(trip.category),
              onPressed: () => viewModel.openTrip(trip.id),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}
