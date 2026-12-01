import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/data/models/expense.dart';
import 'package:tripbudget_app/scenes/expense_form/expense_form_view_model.dart';

import '../../fakes/fakes.dart';

void fillValid(ExpenseFormViewModel vm) {
  vm
    ..updateTrip('trip_0001')
    ..updateDescription('Jantar')
    ..updateAmount('80,5')
    ..updateCategory(ExpenseCategory.food)
    ..updateDate(DateTime(2026, 11, 30));
}

class _ThrowingExpenseRepository extends FakeExpenseRepository {
  @override
  Future<Result<Expense>> create(ExpenseDraft draft) async {
    throw StateError('falha inesperada');
  }
}

void main() {
  test('salvar libera o envio mesmo se o repositório lançar', () async {
    final vm = ExpenseFormViewModel(
      expenseId: null,
      presetTripId: 'trip_0001',
      tripRepository: FakeTripRepository(),
      expenseRepository: _ThrowingExpenseRepository(),
      coordinator: FakeCoordinator(),
    );
    await vm.load();
    vm
      ..updateDescription('Jantar')
      ..updateAmount('120,50')
      ..updateCategory(ExpenseCategory.food)
      ..updateDate(DateTime(2026, 10, 6));

    await expectLater(vm.submit(), throwsStateError);

    expect(vm.saving, isFalse);
  });

  setUpAll(initTestLocales);

  late FakeTripRepository trips;
  late FakeExpenseRepository expenses;
  late FakeCoordinator coordinator;

  setUp(() {
    trips = FakeTripRepository()..trips = [makeTrip()];
    expenses = FakeExpenseRepository()
      ..expenses = [makeExpense(id: 'exp_0001')];
    coordinator = FakeCoordinator();
  });

  ExpenseFormViewModel build({String? expenseId, String? presetTripId}) =>
      ExpenseFormViewModel(
        expenseId: expenseId,
        presetTripId: presetTripId,
        tripRepository: trips,
        expenseRepository: expenses,
        coordinator: coordinator,
      );

  group('validação de apresentação', () {
    Map<String, String> validate({
      String? tripId = 'trip_0001',
      String description = 'Jantar',
      String amount = '80,5',
      ExpenseCategory? category = ExpenseCategory.food,
      bool withDate = true,
    }) => validateExpenseInput(
      tripId: tripId,
      description: description,
      amountText: amount,
      category: category,
      date: withDate ? DateTime(2026, 11, 30) : null,
    );

    test('despesa válida não tem erros', () {
      expect(validate(), isEmpty);
    });

    test('exige viagem, descrição, categoria e data', () {
      final errors = validate(
        tripId: null,
        description: ' ',
        category: null,
        withDate: false,
      );
      expect(
        errors.keys,
        containsAll(['tripId', 'description', 'category', 'date']),
      );
    });

    test('valor zero ou com três casas decimais é rejeitado', () {
      expect(validate(amount: '0')['amount'], isNotNull);
      expect(validate(amount: '1,001')['amount'], isNotNull);
    });
  });

  test('criação com viagem pré-selecionada envia o payload e fecha', () async {
    final vm = build(presetTripId: 'trip_0001');
    await vm.load();
    expect(vm.tripId, 'trip_0001');
    fillValid(vm);

    await vm.submit();

    expect(expenses.created.single.tripId, 'trip_0001');
    expect(expenses.created.single.amount, 80.5);
    expect(expenses.created.single.notes, isNull);
    expect(coordinator.dismissals, [true]);
  });

  test('edição preenche os campos e atualiza a despesa', () async {
    final vm = build(expenseId: 'exp_0001');
    await vm.load();
    expect(vm.state, LoadState.ready);
    expect(vm.description, 'Hospedagem');
    expect(vm.amountText, '1.200,00');
    expect(vm.isEditing, isTrue);

    vm.updateDescription('Hotel');
    await vm.submit();

    expect(expenses.updated.single.$1, 'exp_0001');
    expect(expenses.updated.single.$2.description, 'Hotel');
    expect(coordinator.dismissals, [true]);
  });

  test('excluir despesa fecha a tela com alteração', () async {
    final vm = build(expenseId: 'exp_0001');
    await vm.load();

    await vm.delete();

    expect(expenses.deleted, ['exp_0001']);
    expect(coordinator.dismissals, [true]);
  });

  test('erro de campo do servidor é mostrado no campo', () async {
    expenses.nextFailure = const AppFailure(
      FailureKind.validation,
      fields: {'tripId': 'must reference a trip of this session'},
    );
    final vm = build();
    await vm.load();
    fillValid(vm);

    await vm.submit();

    expect(vm.fieldErrors['tripId'], 'Verifique este campo.');
    expect(coordinator.dismissals, isEmpty);
  });

  test('sem viagens cadastradas a lista de viagens fica vazia', () async {
    trips.trips = [];
    final vm = build();

    await vm.load();

    expect(vm.hasTrips, isFalse);
  });

  test('falha ao carregar viagens vira estado de erro', () async {
    trips.nextFailure = const AppFailure(FailureKind.network);
    final vm = build();

    await vm.load();

    expect(vm.state, LoadState.failure);
  });
}
