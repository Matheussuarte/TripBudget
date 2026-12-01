import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/data/models/expense.dart';
import 'package:tripbudget_app/scenes/expenses/expenses_view_model.dart';

import '../../fakes/fakes.dart';

void main() {
  setUpAll(initTestLocales);

  late FakeExpenseRepository expenses;
  late FakeSummaryRepository summary;
  late FakeCoordinator coordinator;

  ExpensesViewModel build() => ExpensesViewModel(
    expenseRepository: expenses,
    summaryRepository: summary,
    coordinator: coordinator,
  );

  setUp(() {
    expenses = FakeExpenseRepository()
      ..expenses = [
        makeExpense(id: 'exp_0001', category: 'accommodation'),
        makeExpense(id: 'exp_0002', category: 'food', amount: 85),
      ];
    summary = FakeSummaryRepository();
    coordinator = FakeCoordinator();
  });

  test('carrega lista e total geral da sessão', () async {
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.expenses, hasLength(2));
    expect(viewModel.summary!.totalSpent, 1200);
    expect(summary.loads, 1);
  });

  test('o total geral não muda quando há filtro na lista', () async {
    final viewModel = build();
    await viewModel.load();

    viewModel.selectCategory(ExpenseCategory.food);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.expenses, hasLength(1));
    expect(viewModel.summary!.totalSpent, 1200);
    expect(viewModel.hasActiveFilter, isTrue);
  });

  test('busca é aplicada após o atraso de digitação', () async {
    final viewModel = build();

    viewModel.setQuery('hotel');
    await Future<void>.delayed(
      expenseSearchDebounce + const Duration(milliseconds: 50),
    );

    expect(expenses.listCalls.last.query, 'hotel');
    viewModel.dispose();
  });

  test('falha ao carregar o total vira estado de erro', () async {
    summary.nextFailure = const AppFailure(FailureKind.server);
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.failure);
  });

  test('abrir despesa e nova despesa delegam ao coordinator', () async {
    final viewModel = build();

    await viewModel.openExpense('exp_0002');
    await viewModel.openNewExpense();

    expect(coordinator.openedExpenseForms, [
      (expenseId: 'exp_0002', tripId: null),
      (expenseId: null, tripId: null),
    ]);
  });
}
