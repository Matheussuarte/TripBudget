import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/data/models/trip.dart';
import 'package:tripbudget_app/scenes/trip_form/trip_form_view_model.dart';

import '../../fakes/fakes.dart';

class _ThrowingTripRepository extends FakeTripRepository {
  @override
  Future<Result<Trip>> create(TripDraft draft) async {
    throw StateError('falha inesperada');
  }
}

void fillValid(TripFormViewModel vm) {
  vm
    ..updateName('Congresso')
    ..updateDestination('São Paulo, SP')
    ..updateStartDate(DateTime(2026, 10, 5))
    ..updateEndDate(DateTime(2026, 10, 8))
    ..updateBudget('3.200,00')
    ..updateCategory(TripCategory.business);
}

void main() {
  setUpAll(initTestLocales);

  test('salvar libera o envio mesmo se o repositório lançar', () async {
    final vm = TripFormViewModel(
      tripId: null,
      tripRepository: _ThrowingTripRepository(),
      coordinator: FakeCoordinator(),
    );
    await vm.load();
    fillValid(vm);

    await expectLater(vm.submit(), throwsStateError);

    expect(vm.saving, isFalse);
  });

  group('validação de apresentação', () {
    Map<String, String> validate({
      String name = 'Congresso',
      String destination = 'São Paulo, SP',
      DateTime? start,
      DateTime? end,
      String budget = '3200',
      TripCategory? category = TripCategory.business,
    }) => validateTripInput(
      name: name,
      destination: destination,
      startDate: start ?? DateTime(2026, 10, 5),
      endDate: end ?? DateTime(2026, 10, 8),
      budgetText: budget,
      category: category,
    );

    test('formulário válido não tem erros', () {
      expect(validate(), isEmpty);
    });

    test('campos obrigatórios vazios são apontados', () {
      final errors = validate(name: '  ', destination: '', category: null);
      expect(errors.keys, containsAll(['name', 'destination', 'category']));
    });

    test('término anterior ao início é rejeitado', () {
      final errors = validate(
        start: DateTime(2026, 10, 9),
        end: DateTime(2026, 10, 8),
      );
      expect(errors['endDate'], isNotNull);
    });

    test('orçamento zero, negativo, vazio ou com três casas é rejeitado', () {
      expect(validate(budget: '0')['budget'], isNotNull);
      expect(validate(budget: '-5')['budget'], isNotNull);
      expect(validate(budget: '')['budget'], isNotNull);
      expect(validate(budget: '10,001')['budget'], isNotNull);
    });

    test('orçamento em formato pt-BR com duas casas é aceito', () {
      expect(validate(budget: '5.000,50'), isEmpty);
      expect(validate(budget: '5000'), isEmpty);
    });
  });

  test('criação envia payload e fecha com sucesso', () async {
    final trips = FakeTripRepository();
    final coordinator = FakeCoordinator();
    final vm = TripFormViewModel(
      tripId: null,
      tripRepository: trips,
      coordinator: coordinator,
    );
    await vm.load();
    fillValid(vm);

    await vm.submit();

    expect(trips.created.single.budget, 3200);
    expect(trips.created.single.category, TripCategory.business);
    expect(trips.created.single.description, isNull);
    expect(coordinator.dismissals, [true]);
  });

  test('descrição só com espaços vira nula', () async {
    final trips = FakeTripRepository();
    final coordinator = FakeCoordinator();
    final vm = TripFormViewModel(
      tripId: null,
      tripRepository: trips,
      coordinator: coordinator,
    );
    await vm.load();
    fillValid(vm);
    vm.updateDescription('   ');

    await vm.submit();

    expect(trips.created.single.description, isNull);
  });

  test('edição preenche campos a partir da viagem e atualiza', () async {
    final trips = FakeTripRepository()..trips = [makeTrip(id: 'trip_0001')];
    final coordinator = FakeCoordinator();
    final vm = TripFormViewModel(
      tripId: 'trip_0001',
      tripRepository: trips,
      coordinator: coordinator,
    );

    await vm.load();
    expect(vm.state, LoadState.ready);
    expect(vm.name, 'Férias do Rio');
    expect(vm.budgetText, '5.000,00');
    expect(vm.isEditing, isTrue);

    vm.updateName('Férias de verão');
    await vm.submit();

    expect(trips.updated.single.$1, 'trip_0001');
    expect(trips.updated.single.$2.name, 'Férias de verão');
    expect(coordinator.dismissals, [true]);
  });

  test(
    'erro de campo do servidor aparece em todos os campos enviados',
    () async {
      final trips = FakeTripRepository()
        ..nextFailure = const AppFailure(
          FailureKind.validation,
          fields: {'budget': 'must be greater than zero'},
        );
      final coordinator = FakeCoordinator();
      final vm = TripFormViewModel(
        tripId: null,
        tripRepository: trips,
        coordinator: coordinator,
      );
      await vm.load();
      fillValid(vm);

      await vm.submit();

      expect(vm.fieldErrors['budget'], 'Verifique este campo.');
      expect(coordinator.dismissals, isEmpty);
      expect(vm.saving, isFalse);
    },
  );

  test('falha de rede mantém o formulário e mostra mensagem', () async {
    final trips = FakeTripRepository()
      ..nextFailure = const AppFailure(FailureKind.timeout);
    final coordinator = FakeCoordinator();
    final vm = TripFormViewModel(
      tripId: null,
      tripRepository: trips,
      coordinator: coordinator,
    );
    await vm.load();
    fillValid(vm);

    await vm.submit();

    expect(vm.formError, 'A requisição demorou demais. Tente novamente.');
    expect(coordinator.dismissals, isEmpty);
  });

  test('envio duplicado não cria duas viagens', () async {
    final trips = FakeTripRepository();
    final coordinator = FakeCoordinator();
    final vm = TripFormViewModel(
      tripId: null,
      tripRepository: trips,
      coordinator: coordinator,
    );
    await vm.load();
    fillValid(vm);

    await Future.wait([vm.submit(), vm.submit()]);

    expect(trips.created, hasLength(1));
  });
}
