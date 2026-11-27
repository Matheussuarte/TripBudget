import 'package:flutter/material.dart';
import 'package:tripbudget_design_system/design_system.dart';
import 'foundations_scene.dart';
import 'components_scene.dart';

class CatalogScene extends StatelessWidget {
  const CatalogScene({super.key});
  @override
  Widget build(BuildContext context) {
    final entries = <(String, String, IconData, Widget)>[
      ('Foundations', 'Cores, tipografia, espaçamento e raios', Icons.palette_outlined, const FoundationsScene()),
      ('Botões e campos', 'Button, TextField e PasswordField', Icons.edit_outlined, const ComponentsScene(group: 0)),
      ('Seleção e controles', 'Dropdown, Chip, Checkbox, Radio e Switch', Icons.tune, const ComponentsScene(group: 1)),
      ('Cards e orçamento', 'TripCard, ExpenseCard, ProgressBar e BudgetSummary', Icons.account_balance_wallet_outlined, const ComponentsScene(group: 2)),
      ('Feedback e estados', 'Alert, Modal, EmptyState e StateView', Icons.info_outline, const ComponentsScene(group: 3)),
      ('Navegação e auxiliares', 'AppBar, BottomNavigation, Scaffold, Surface, Gap, MoneyText e SectionHeader', Icons.dashboard_outlined, const ComponentsScene(group: 4)),
    ];
    return AppScaffold(appBar: const TripBudgetAppBar(title: 'Design System Sample'), body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
      Text('TripBudget', style: Theme.of(context).textTheme.headlineLarge),
      const Gap.sm(),
      const Text('Catálogo de componentes • 23 widgets reutilizáveis'),
      const Gap.md(),
      for (final entry in entries) ...[
        AppSurface(onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => entry.$4)), child: Row(children: [Icon(entry.$3, color: AppColors.primary), const Gap.md(), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.$1, style: Theme.of(context).textTheme.titleMedium), Text(entry.$2)])), const Icon(Icons.chevron_right)])),
        const Gap.sm(),
      ],
    ]));
  }
}
