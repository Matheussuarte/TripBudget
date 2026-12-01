import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/summary_repository.dart';
import 'expenses_view.dart';
import 'expenses_view_model.dart';

/// Monta a Scene Despesas e carrega lista e total ao ser criada.
abstract final class ExpensesFactory {
  static Widget make({
    required ExpenseRepository expenseRepository,
    required SummaryRepository summaryRepository,
    required AppCoordinator coordinator,
  }) {
    return ChangeNotifierProvider<ExpensesViewModel>(
      create: (_) => ExpensesViewModel(
        expenseRepository: expenseRepository,
        summaryRepository: summaryRepository,
        coordinator: coordinator,
      )..load(),
      child: const ExpensesView(),
    );
  }
}
