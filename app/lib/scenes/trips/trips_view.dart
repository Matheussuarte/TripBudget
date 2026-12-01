import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/format/formats.dart';
import '../../core/presentation/budget_tone.dart';
import '../../core/presentation/category_icons.dart';
import '../../core/presentation/load_state.dart';
import '../../data/models/trip.dart';
import 'trips_view_model.dart';

class TripsView extends StatelessWidget {
  const TripsView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TripsViewModel>();

    return AppScaffold(
      appBar: const TripBudgetAppBar(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nova viagem',
        onPressed: () => viewModel.openNewTrip(),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Minhas viagens',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Acompanhe seu orçamento e organize seus gastos.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Buscar viagem',
            hint: 'Nome ou destino',
            prefixIcon: Icons.search,
            onChanged: viewModel.setQuery,
          ),
          const SizedBox(height: AppSpacing.sm),
          _StatusFilters(viewModel: viewModel),
          const SizedBox(height: AppSpacing.md),
          _TripsList(viewModel: viewModel),
        ],
      ),
    );
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({required this.viewModel});

  final TripsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final options = <(String, TripStatus?)>[
      ('Todas', null),
      ('Em andamento', TripStatus.inProgress),
      ('Próximas', TripStatus.upcoming),
      ('Concluídas', TripStatus.completed),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (label, status) in options) ...[
            CategoryChip(
              label: label,
              selected: viewModel.status == status,
              onSelected: (_) => viewModel.selectStatus(status),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _TripsList extends StatelessWidget {
  const _TripsList({required this.viewModel});

  final TripsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    switch (viewModel.state) {
      case LoadState.loading:
        return const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: StateView.loading(message: 'Carregando viagens...'),
        );
      case LoadState.failure:
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: StateView.error(
            message: viewModel.errorMessage ?? '',
            onRetry: () => viewModel.load(),
          ),
        );
      case LoadState.ready:
        if (viewModel.trips.isEmpty) {
          return viewModel.hasActiveFilter
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: StateView.empty(
                    title: 'Nenhuma viagem encontrada',
                    message: 'Ajuste a busca ou o filtro de status.',
                  ),
                )
              : EmptyState.trips(onAction: () => viewModel.openNewTrip());
        }
        return Column(
          children: [
            for (final trip in viewModel.trips) ...[
              _TripItem(trip: trip, onOpen: () => viewModel.openTrip(trip.id)),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
    }
  }
}

class _TripItem extends StatelessWidget {
  const _TripItem({required this.trip, required this.onOpen});

  final Trip trip;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return TripCard(
      title: trip.name,
      destination: trip.destination,
      budget: trip.budget,
      spent: trip.totalSpent,
      percent: trip.usedPercentage,
      tone: budgetToneFor(budget: trip.budget, spent: trip.totalSpent),
      period: formatPeriod(trip.startDate, trip.endDate),
      icon: tripCategoryIcon(trip.category),
      onPressed: onOpen,
    );
  }
}
