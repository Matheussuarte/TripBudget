import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/data/models/expense.dart';
import 'package:tripbudget_app/scenes/trip_details/trip_details_view_model.dart';

import '../../fakes/fakes.dart';

void main() {
  setUpAll(initTestLocales);

  late FakeTripRepository trips;
  late FakeExpenseRepository expenses;
  late FakeCoordinator coordinator;

  TripDetailsViewModel build() => TripDetailsViewModel(
    tripId: 'trip_0001',
    tripRepository: trips,
    expenseRepository: expenses,
    coordinator: coordinator,
  );

  setUp(() {
    trips = FakeTripRepository()..trips = [makeTrip()];
    expenses = FakeExpenseRepository()
      ..expenses = [
        makeExpense(id: 'exp_0001', category: 'accommodation'),
        makeExpense(id: 'exp_0002', category: 'food', amount: 85),
      ];
    coordinator = FakeCoordinator();
  });

  test('carrega viagem e despesas da viagem', () async {
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.trip!.name, 'Férias do Rio');
    expect(viewModel.expenses, hasLength(2));
    expect(expenses.listCalls.single.tripId, 'trip_0001');
  });

  test('filtro de categoria vai para a API e marca filtro ativo', () async {
    final viewModel = build();
    await viewModel.load();

    viewModel.selectCategory(ExpenseCategory.food);
    await Future<void>.delayed(Duration.zero);

    expect(expenses.listCalls.last.category, ExpenseCategory.food);
    expect(viewModel.hasActiveFilter, isTrue);
  });

  test('categoria sem despesas mostra lista vazia com filtro ativo', () async {
    final viewModel = build();
    await viewModel.load();

    viewModel.selectCategory(ExpenseCategory.transport);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.expenses, isEmpty);
    expect(viewModel.hasActiveFilter, isTrue);
  });

  test('editar viagem recarrega; fechar não repropaga a alteração', () async {
    coordinator.tripFormResult = true;
    final viewModel = build();
    await viewModel.load();

    await viewModel.editTrip();

    expect(coordinator.openedTripForms, ['trip_0001']);
    // A origem já foi atualizada pelo salvamento do formulário (dataVersion).
    viewModel.close();
    expect(coordinator.dismissals, [false]);
  });

  test('fechar sem alterações devolve falso', () async {
    final viewModel = build();
    await viewModel.load();

    viewModel.close();

    expect(coordinator.dismissals, [false]);
  });

  test('nova despesa pré-seleciona a viagem', () async {
    final viewModel = build();
    await viewModel.load();

    await viewModel.addExpense();

    expect(coordinator.openedExpenseForms.single.tripId, 'trip_0001');
    expect(coordinator.openedExpenseForms.single.expenseId, isNull);
  });

  test('excluir viagem fecha a tela com alteração', () async {
    final viewModel = build();
    await viewModel.load();

    await viewModel.deleteTrip();

    expect(trips.deleted, ['trip_0001']);
    expect(coordinator.dismissals, [true]);
  });

  test('falha ao excluir mantém a tela e mostra a mensagem', () async {
    trips.nextFailure = const AppFailure(FailureKind.server);
    final viewModel = build();
    await viewModel.load();

    await viewModel.deleteTrip();

    expect(coordinator.dismissals, isEmpty);
    expect(
      viewModel.errorMessage,
      'Erro interno no servidor. Tente novamente.',
    );
    expect(viewModel.deleting, isFalse);
  });

  test('falha ao carregar vira estado de erro', () async {
    trips.nextFailure = const AppFailure(FailureKind.timeout);
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.failure);
  });
}
