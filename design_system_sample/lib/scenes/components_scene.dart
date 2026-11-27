import 'package:flutter/material.dart';
import 'package:tripbudget_design_system/design_system.dart';

class ComponentsScene extends StatefulWidget {
  const ComponentsScene({super.key, required this.group});
  final int group;
  @override
  State<ComponentsScene> createState() => _ComponentsSceneState();
}

class _ComponentsSceneState extends State<ComponentsScene> {
  bool checked = false, switched = true, dismissed = false;
  String? category, radio = 'a';
  String chip = 'Todas';
  double percent = 45;
  int navigation = 0;
  final focus = FocusNode();
  final controller = TextEditingController();
  @override
  void dispose() { focus.dispose(); controller.dispose(); super.dispose(); }
  void notify(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
  Widget section(String title, List<Widget> children) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: AppSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SectionHeader(title: title), const Gap.sm(), for (final child in children) ...[child, const Gap.sm()]])));
  List<Widget> buttons() => [
    section('AppButton', [AppButton(label: 'Primary', onPressed: () => notify('Primary')), AppButton(label: 'Com ícone', icon: Icons.add, onPressed: () => notify('Ícone')), AppButton.secondary(label: 'Secondary', onPressed: () => notify('Secondary')), AppButton.secondary(label: 'Secondary com ícone', icon: Icons.edit, onPressed: () => notify('Secondary')), AppButton.danger(label: 'Danger', onPressed: () => notify('Danger')), const AppButton(label: 'Disabled', onPressed: null), const AppButton.secondary(label: 'Secondary disabled', onPressed: null), AppButton(label: 'Loading', isLoading: true, onPressed: () {}), Align(alignment: Alignment.centerLeft, child: AppButton(label: 'Compacto', expanded: false, onPressed: () => notify('Compacto')))]),
    section('AppTextField', [const AppTextField(label: 'Default', hint: 'Digite o destino'), AppTextField(label: 'Focus (toque para editar)', focusNode: focus, controller: controller, prefixIcon: Icons.place_outlined), AppButton.secondary(label: 'Ativar foco', onPressed: focus.requestFocus), const AppTextField(label: 'Error', errorText: 'Campo obrigatório'), const AppTextField(label: 'Disabled', enabled: false, hint: 'Indisponível'), const AppTextField(label: 'Descrição', maxLines: 3, helperText: 'Opcional'), const AppTextField(label: 'Somente leitura', readOnly: true, hint: 'Não editável')]),
    section('PasswordField', [const PasswordField(), const PasswordField(errorText: 'Senha inválida'), const PasswordField(enabled: false)]),
  ];
  static const options = [DropdownOption(value: 'a', label: 'Alimentação', icon: Icons.restaurant), DropdownOption(value: 'b', label: 'Transporte', icon: Icons.directions_bus), DropdownOption(value: 'c', label: 'Hospedagem', icon: Icons.hotel)];
  List<Widget> controls() => [
    section('AppDropdown', [AppDropdown<String>(label: 'Categoria', options: options, value: category, onChanged: (v) => setState(() => category = v)), const AppDropdown<String>(label: 'Selecionado', options: options, value: 'a', onChanged: null), AppDropdown<String>(label: 'Error', options: options, value: null, errorText: 'Selecione uma categoria', onChanged: (v) => setState(() => category = v)), const AppDropdown<String>(label: 'Disabled', options: options, value: null, onChanged: null)]),
    section('CategoryChip', [Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [for (final label in ['Todas', 'Alimentação', 'Transporte']) CategoryChip(label: label, selected: chip == label, onSelected: (_) => setState(() => chip = label)), const CategoryChip(label: 'Disabled'), CategoryChip(label: 'Com ícone', icon: Icons.flight, selected: chip == 'Com ícone', onSelected: (_) => setState(() => chip = 'Com ícone'))])]),
    section('AppCheckbox', [AppCheckbox(label: 'Interativo', value: checked, onChanged: (v) => setState(() => checked = v)), AppCheckbox(label: 'Error', value: false, error: true, onChanged: (_) => notify('Error')), const AppCheckbox(label: 'Disabled marcado', value: true, onChanged: null), const AppCheckbox(label: 'Disabled desmarcado', value: false, onChanged: null)]),
    section('AppRadioButton', [for (final v in ['a','b']) AppRadioButton<String>(label: 'Opção $v', value: v, groupValue: radio, onChanged: (v) => setState(() => radio = v)), AppRadioButton<String>(label: 'Error', value: 'c', groupValue: radio, error: true, onChanged: (v) => setState(() => radio = v)), const AppRadioButton<String>(label: 'Disabled', value: 'd', groupValue: 'd', onChanged: null)]),
    section('AppSwitch', [AppSwitch(label: 'Interativo', value: switched, onChanged: (v) => setState(() => switched = v)), AppSwitch(label: 'Error', value: switched, error: true, onChanged: (v) => setState(() => switched = v)), const AppSwitch(label: 'Disabled ligado', value: true, onChanged: null), const AppSwitch(label: 'Disabled desligado', value: false, onChanged: null)]),
  ];
  List<Widget> cards() => [
    section('TripCard', [TripCard(title: 'Férias do Rio', destination: 'Rio de Janeiro, RJ', budget: 5000, spent: 2250, percent: 45, period: '10/12 – 20/12', statusLabel: 'Próxima', onPressed: () => notify('Ver detalhes')), const TripCard(title: 'Gramado', destination: 'Gramado, RS', budget: 4000, spent: 3400, percent: 85, showButton: false), const TripCard(title: 'Porto de Galinhas', destination: 'Ipojuca, PE', budget: 3000, spent: 3600, percent: 120)]),
    section('ExpenseCard', [for (final variant in ExpenseCardVariant.values) ...[Text(variant.name), ExpenseCard(description: 'Hospedagem', category: 'Hotel', dateLabel: '10/12', amount: 1200, icon: Icons.hotel, variant: variant, onTap: () => notify(variant.name))], ExpenseCard(description: 'Passeio', category: 'Lazer', dateLabel: '12/12', amount: 200, trailing: IconButton(icon: const Icon(Icons.more_vert), onPressed: () => notify('Ações')))]),
    section('AppProgressBar', [for (final p in [0.0,45.0,79.0,80.0,99.0,100.0,125.0]) AppProgressBar(percent: p), AppProgressBar(percent: percent, caption: 'Interativo'), Slider(value: percent, min: 0, max: 150, divisions: 150, label: '${percent.round()}%', onChanged: (v) => setState(() => percent = v))]),
    section('BudgetSummary', [const BudgetSummary(budget: 5000, spent: 2250, balance: 2750, percent: 45), const BudgetSummary(budget: 5000, spent: 4250, balance: 750, percent: 85), const BudgetSummary(budget: 5000, spent: 6000, balance: -1000, percent: 120)]),
  ];
  List<Widget> feedback() => [
    section('AppAlert', [for (final variant in AlertVariant.values) AppAlert(title: variant.name, message: 'Mensagem de demonstração.', variant: variant), if (!dismissed) AppAlert(title: 'Dispensável', message: 'Toque para fechar.', onDismiss: () => setState(() => dismissed = true)), AppButton.secondary(label: 'Restaurar alerta', onPressed: () => setState(() => dismissed = false))]),
    section('AppModal', [for (final variant in ModalVariant.values) AppButton.secondary(label: 'Abrir ${variant.name}', onPressed: () async { final result = await AppModal.show(context, title: variant.name, message: 'Modal de demonstração.', variant: variant); if (!mounted) return; notify('Resultado: $result'); })]),
    section('EmptyState', [EmptyState.trips(onAction: () => notify('Nova viagem')), EmptyState.expenses(onAction: () => notify('Nova despesa')), const EmptyState(title: 'Sem resultados', message: 'Nenhum item encontrado.')]),
    section('StateView', [const StateView.loading(), const StateView.empty(title: 'Vazio', message: 'Sem dados.'), StateView.error(message: 'Falha simulada.', onRetry: () => notify('Tentativa simulada'))]),
  ];
  List<Widget> helpers() => [
    section('TripBudgetAppBar / AppScaffold', [AppButton(label: 'Abrir exemplo de navegação', onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const _NavigationDemo())))]),
    section('AppBottomNavigation', [AppBottomNavigation(selectedIndex: navigation, onSelected: (v) => setState(() => navigation = v)), Text('Destino selecionado: $navigation')]),
    section('AppSurface', [const AppSurface(child: Text('Superfície padrão')), AppSurface(background: AppColors.primaryTint, onTap: () => notify('Superfície tocada'), child: const Text('Superfície interativa'))]),
    section('MoneyText', [const MoneyText(5000), const MoneyText(-125.50, color: AppColors.error), const MoneyText(0)]),
    section('Gap', [const Text('Antes'), const Gap.lg(), const Text('Depois de Gap.lg')]),
    section('SectionHeader', [SectionHeader(title: 'Minhas viagens', actionLabel: 'Ver todas', onAction: () => notify('Ver todas'))]),
  ];
  @override
  Widget build(BuildContext context) {
    final (title, children) = switch (widget.group) {0 => ('Botões e campos', buttons()), 1 => ('Seleção e controles', controls()), 2 => ('Cards e orçamento', cards()), 3 => ('Feedback e estados', feedback()), _ => ('Navegação e auxiliares', helpers())};
    return AppScaffold(appBar: TripBudgetAppBar(title: title, showBack: true), body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: children));
  }
}

class _NavigationDemo extends StatefulWidget {
  const _NavigationDemo();
  @override
  State<_NavigationDemo> createState() => _NavigationDemoState();
}
class _NavigationDemoState extends State<_NavigationDemo> {
  int index = 0;
  @override
  Widget build(BuildContext context) => AppScaffold(appBar: TripBudgetAppBar(title: ['Início','Viagens','Despesas'][index], showBack: true, actions: [IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ação da AppBar'))), icon: const Icon(Icons.info_outline))]), body: Center(child: Text('Destino $index')), bottomNavigationBar: AppBottomNavigation(selectedIndex: index, onSelected: (v) => setState(() => index = v)));
}
