import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/format/formats.dart';
import '../../core/presentation/category_icons.dart';
import '../../core/presentation/load_state.dart';
import '../../data/models/expense.dart';
import 'expense_form_view_model.dart';

/// Formulário de despesa, usado na criação e na edição.
class ExpenseFormView extends StatelessWidget {
  const ExpenseFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpenseFormViewModel>();

    return AppScaffold(
      appBar: TripBudgetAppBar(
        title: viewModel.isEditing ? 'Editar despesa' : 'Nova despesa',
        showBack: true,
      ),
      body: switch (viewModel.state) {
        LoadState.loading => const StateView.loading(
          message: 'Carregando despesa...',
        ),
        LoadState.failure => StateView.error(
          message: viewModel.formError ?? '',
          onRetry: () => viewModel.load(),
        ),
        LoadState.ready => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _ExpenseFormBody(viewModel: viewModel),
        ),
      },
    );
  }
}

class _ExpenseFormBody extends StatefulWidget {
  const _ExpenseFormBody({required this.viewModel});

  final ExpenseFormViewModel viewModel;

  @override
  State<_ExpenseFormBody> createState() => _ExpenseFormBodyState();
}

class _ExpenseFormBodyState extends State<_ExpenseFormBody> {
  late final TextEditingController _description;
  late final TextEditingController _amount;
  late final TextEditingController _date;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final vm = widget.viewModel;
    _description = TextEditingController(text: vm.description);
    _amount = TextEditingController(text: vm.amountText);
    _date = TextEditingController(
      text: vm.date == null ? '' : formatFieldDate(vm.date!),
    );
    _notes = TextEditingController(text: vm.notes);
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _date.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate(ExpenseFormViewModel vm) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) {
      return;
    }
    _date.text = formatFieldDate(picked);
    vm.updateDate(picked);
  }

  Future<void> _confirmDelete(ExpenseFormViewModel vm) async {
    final confirmed = await AppModal.show(
      context,
      title: 'Excluir despesa',
      message: 'Esta despesa será removida do total da viagem.',
      variant: ModalVariant.danger,
      confirmLabel: 'Excluir',
    );
    if (confirmed == true) {
      await vm.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExpenseFormViewModel>();
    final errors = vm.fieldErrors;
    final busy = vm.saving || vm.deleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!vm.hasTrips) ...[
          const AppAlert(
            title: 'Nenhuma viagem cadastrada',
            message: 'Cadastre uma viagem antes de registrar despesas.',
            variant: AlertVariant.warning,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (vm.formError != null) ...[
          AppAlert(
            title: 'Não foi possível salvar',
            message: vm.formError!,
            variant: AlertVariant.error,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppDropdown<String>(
          label: 'Viagem',
          hint: 'Selecione a viagem',
          value: vm.tripId,
          options: [
            for (final trip in vm.trips)
              DropdownOption(
                value: trip.id,
                label: trip.name,
                icon: tripCategoryIcon(trip.category),
              ),
          ],
          errorText: errors['tripId'],
          onChanged: busy ? null : vm.updateTrip,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Descrição da despesa',
          hint: 'Ex.: Diária do hotel',
          controller: _description,
          enabled: !busy,
          errorText: errors['description'],
          onChanged: vm.updateDescription,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Valor',
          hint: 'Ex.: 85,00',
          controller: _amount,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: errors['amount'],
          onChanged: vm.updateAmount,
        ),
        const SizedBox(height: AppSpacing.md),
        AppDropdown<ExpenseCategory>(
          label: 'Categoria',
          hint: 'Selecione a categoria',
          value: vm.category,
          options: [
            for (final category in ExpenseCategory.values)
              DropdownOption(
                value: category,
                label: category.label,
                icon: expenseCategoryIcon(category),
              ),
          ],
          errorText: errors['category'],
          onChanged: busy ? null : vm.updateCategory,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Data da despesa',
          hint: 'dd/mm/aaaa',
          controller: _date,
          readOnly: true,
          enabled: !busy,
          prefixIcon: Icons.calendar_today_outlined,
          errorText: errors['date'],
          onTap: () => _pickDate(vm),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Observação (opcional)',
          hint: 'Adicione uma observação...',
          controller: _notes,
          enabled: !busy,
          maxLines: 3,
          onChanged: vm.updateNotes,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Salvar despesa',
          isLoading: vm.saving,
          onPressed: vm.hasTrips ? () => vm.submit() : null,
        ),
        if (vm.isEditing) ...[
          const SizedBox(height: AppSpacing.sm),
          AppButton.danger(
            label: 'Excluir despesa',
            isLoading: vm.deleting,
            onPressed: busy ? null : () => _confirmDelete(vm),
          ),
        ],
      ],
    );
  }
}
