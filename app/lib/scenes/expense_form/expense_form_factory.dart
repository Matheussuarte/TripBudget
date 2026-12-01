import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/trip_repository.dart';
import 'expense_form_view.dart';
import 'expense_form_view_model.dart';

/// Monta o formulário de despesa. Sem [expenseId] cria; com ele, edita.
/// [presetTripId] pré-seleciona a viagem ao criar a partir do detalhe.
abstract final class ExpenseFormFactory {
  static Widget make({
    String? expenseId,
    String? presetTripId,
    required TripRepository tripRepository,
    required ExpenseRepository expenseRepository,
    required AppCoordinator coordinator,
  }) {
    return ChangeNotifierProvider<ExpenseFormViewModel>(
      create: (_) => ExpenseFormViewModel(
        expenseId: expenseId,
        presetTripId: presetTripId,
        tripRepository: tripRepository,
        expenseRepository: expenseRepository,
        coordinator: coordinator,
      )..load(),
      child: const ExpenseFormView(),
    );
  }
}
