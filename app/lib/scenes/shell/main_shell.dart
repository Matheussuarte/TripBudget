import 'package:flutter/material.dart';
import 'package:tripbudget_design_system/design_system.dart';

import '../../core/navigation/app_coordinator.dart';

/// Área logada: barra de navegação e a Scene da aba atual.
///
/// Cada aba é recriada ao trocar de aba ou quando um dado muda, então as listas
/// são sempre recarregadas do servidor.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.coordinator});

  final AppCoordinator coordinator;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppTab>(
      valueListenable: coordinator.tab,
      builder: (context, tab, _) {
        return ValueListenableBuilder<int>(
          valueListenable: coordinator.dataVersion,
          builder: (context, version, _) {
            return Scaffold(
              body: KeyedSubtree(
                key: ValueKey('${tab.name}-$version'),
                child: coordinator.buildTab(tab),
              ),
              bottomNavigationBar: AppBottomNavigation(
                selectedIndex: tab.index,
                onSelected: (index) =>
                    coordinator.selectTab(AppTab.values[index]),
              ),
            );
          },
        );
      },
    );
  }
}
