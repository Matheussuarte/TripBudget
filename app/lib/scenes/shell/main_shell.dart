import 'package:flutter/material.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/navigation/app_coordinator.dart';

/// Área logada: barra de navegação e a Scene da aba atual.
///
/// A aba é recriada só ao trocar de aba. Alterações de dados chegam pelo
/// `dataVersion` e são tratadas dentro das ViewModels, que recarregam sem perder
/// busca e filtros.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.coordinator});

  final AppCoordinator coordinator;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppTab>(
      valueListenable: coordinator.tab,
      builder: (context, tab, _) {
        return Scaffold(
          body: KeyedSubtree(
            key: ValueKey(tab.name),
            child: coordinator.buildTab(tab),
          ),
          bottomNavigationBar: AppBottomNavigation(
            selectedIndex: tab.index,
            onSelected: (index) => coordinator.selectTab(AppTab.values[index]),
          ),
        );
      },
    );
  }
}
