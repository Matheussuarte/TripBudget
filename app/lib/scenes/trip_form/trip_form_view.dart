import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/format/formats.dart';
import '../../core/presentation/category_icons.dart';
import '../../core/presentation/load_state.dart';
import '../../data/models/trip.dart';
import 'trip_form_view_model.dart';

/// Formulário de viagem, usado na criação e na edição.
class TripFormView extends StatelessWidget {
  const TripFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TripFormViewModel>();

    return AppScaffold(
      appBar: TripBudgetAppBar(
        title: viewModel.isEditing ? 'Editar viagem' : 'Nova viagem',
        showBack: true,
      ),
      body: switch (viewModel.state) {
        LoadState.loading => const StateView.loading(
          message: 'Carregando viagem...',
        ),
        LoadState.failure => StateView.error(
          message: viewModel.formError ?? '',
          onRetry: () => viewModel.load(),
        ),
        LoadState.ready => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _TripFormBody(viewModel: viewModel),
        ),
      },
    );
  }
}

class _TripFormBody extends StatefulWidget {
  const _TripFormBody({required this.viewModel});

  final TripFormViewModel viewModel;

  @override
  State<_TripFormBody> createState() => _TripFormBodyState();
}

class _TripFormBodyState extends State<_TripFormBody> {
  late final TextEditingController _name;
  late final TextEditingController _destination;
  late final TextEditingController _startDate;
  late final TextEditingController _endDate;
  late final TextEditingController _budget;
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    _name = TextEditingController(text: vm.name);
    _destination = TextEditingController(text: vm.destination);
    _startDate = TextEditingController(
      text: vm.startDate == null ? '' : formatFieldDate(vm.startDate!),
    );
    _endDate = TextEditingController(
      text: vm.endDate == null ? '' : formatFieldDate(vm.endDate!),
    );
    _budget = TextEditingController(text: vm.budgetText);
    _description = TextEditingController(text: vm.description);
  }

  @override
  void dispose() {
    _name.dispose();
    _destination.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _budget.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? current,
    required TextEditingController controller,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) {
      return;
    }
    controller.text = formatFieldDate(picked);
    onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripFormViewModel>();
    final errors = vm.fieldErrors;
    final busy = vm.saving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.formError != null) ...[
          AppAlert(
            title: 'Não foi possível salvar',
            message: vm.formError!,
            variant: AlertVariant.error,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppTextField(
          label: 'Nome da viagem',
          hint: 'Ex.: Férias no Rio de Janeiro',
          controller: _name,
          enabled: !busy,
          errorText: errors['name'],
          onChanged: vm.updateName,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Destino',
          hint: 'Ex.: Rio de Janeiro, RJ',
          controller: _destination,
          enabled: !busy,
          prefixIcon: Icons.place_outlined,
          errorText: errors['destination'],
          onChanged: vm.updateDestination,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Data de início',
                hint: 'dd/mm/aaaa',
                controller: _startDate,
                readOnly: true,
                enabled: !busy,
                prefixIcon: Icons.calendar_today_outlined,
                errorText: errors['startDate'],
                onTap: () => _pickDate(
                  current: vm.startDate,
                  controller: _startDate,
                  onPicked: vm.updateStartDate,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppTextField(
                label: 'Data de término',
                hint: 'dd/mm/aaaa',
                controller: _endDate,
                readOnly: true,
                enabled: !busy,
                prefixIcon: Icons.calendar_today_outlined,
                errorText: errors['endDate'],
                onTap: () => _pickDate(
                  current: vm.endDate,
                  controller: _endDate,
                  onPicked: vm.updateEndDate,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Orçamento total',
          hint: 'Ex.: 5.000,00',
          controller: _budget,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: errors['budget'],
          onChanged: vm.updateBudget,
        ),
        const SizedBox(height: AppSpacing.md),
        AppDropdown<TripCategory>(
          label: 'Categoria',
          hint: 'Selecione a categoria',
          value: vm.category,
          options: [
            for (final category in TripCategory.values)
              DropdownOption(
                value: category,
                label: category.label,
                icon: tripCategoryIcon(category),
              ),
          ],
          errorText: errors['category'],
          onChanged: busy ? null : vm.updateCategory,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Descrição (opcional)',
          hint: 'Adicione uma observação',
          controller: _description,
          enabled: !busy,
          maxLines: 3,
          errorText: errors['description'],
          onChanged: vm.updateDescription,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Salvar viagem',
          isLoading: busy,
          onPressed: () => vm.submit(),
        ),
      ],
    );
  }
}
