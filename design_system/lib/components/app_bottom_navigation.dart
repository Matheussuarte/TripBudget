import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.selectedIndex, required this.onSelected}) : assert(selectedIndex >= 0 && selectedIndex < 3);
  final int selectedIndex; final ValueChanged<int> onSelected;
  @override Widget build(BuildContext context) => NavigationBar(selectedIndex: selectedIndex, onDestinationSelected: onSelected, destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_outlined, color: AppColors.primary), label: 'Início'), NavigationDestination(icon: Icon(Icons.flight_outlined), selectedIcon: Icon(Icons.flight_outlined, color: AppColors.primary), label: 'Viagens'), NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary), label: 'Despesas')]);
}
