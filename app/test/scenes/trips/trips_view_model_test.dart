import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/data/models/trip.dart';
import 'package:tripbudget_app/scenes/trips/trips_view_model.dart';

import '../../fakes/fakes.dart';

void main() {
  setUpAll(initTestLocales);

  late FakeTripRepository trips;
  late FakeCoordinator coordinator;

  TripsViewModel build() =>
      TripsViewModel(tripRepository: trips, coordinator: coordinator);

  setUp(() {
    trips = FakeTripRepository()
      ..trips = [makeTrip(id: 'trip_0001'), makeTrip(id: 'trip_0002')];
    coordinator = FakeCoordinator();
  });

  test('carrega todas as viagens sem filtro', () async {
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.trips, hasLength(2));
    expect(viewModel.hasActiveFilter, isFalse);
    expect(trips.listCalls.single.status, isNull);
  });

  test('alteração de dados recarrega preservando busca e filtro', () async {
    final viewModel = build();
    await viewModel.load();
    viewModel.selectStatus(TripStatus.inProgress);
    viewModel.setQuery('Rio');
    await Future<void>.delayed(
      tripSearchDebounce + const Duration(milliseconds: 50),
    );
    final callsBefore = trips.listCalls.length;

    coordinator.bumpDataVersion();
    await Future<void>.delayed(Duration.zero);

    expect(trips.listCalls.length, callsBefore + 1);
    expect(trips.listCalls.last.query, 'Rio');
    expect(trips.listCalls.last.status, TripStatus.inProgress);
    expect(viewModel.query, 'Rio');
    expect(viewModel.status, TripStatus.inProgress);
  });

  test('filtro de status é enviado à API', () async {
    final viewModel = build();

    viewModel.selectStatus(TripStatus.inProgress);
    await Future<void>.delayed(Duration.zero);

    expect(trips.listCalls.last.status, TripStatus.inProgress);
    expect(viewModel.hasActiveFilter, isTrue);
  });

  test('busca é aplicada após o atraso de digitação', () async {
    final viewModel = build();

    viewModel.setQuery('Rio');
    expect(trips.listCalls, isEmpty, reason: 'ainda dentro do atraso');

    await Future<void>.delayed(
      tripSearchDebounce + const Duration(milliseconds: 50),
    );

    expect(trips.listCalls.last.query, 'Rio');
    viewModel.dispose();
  });

  test('só a resposta mais recente é aplicada', () async {
    final viewModel = build();
    final slow = Completer<void>();
    trips.gate = slow;

    final first = viewModel.load();
    trips.gate = null;
    final second = viewModel.load();

    await second;
    trips.trips = [makeTrip(id: 'trip_9999')];
    slow.complete();
    await first;

    expect(viewModel.trips.map((t) => t.id), ['trip_0001', 'trip_0002']);
  });

  test('falha da API vira estado de erro', () async {
    trips.nextFailure = const AppFailure(FailureKind.network);
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.failure);
    expect(viewModel.errorMessage, contains('conectar'));
  });

  test('abrir viagem e nova viagem delegam ao coordinator', () async {
    final viewModel = build();

    await viewModel.openTrip('trip_0002');
    await viewModel.openNewTrip();

    expect(coordinator.openedTrips, ['trip_0002']);
    expect(coordinator.openedTripForms, [null]);
  });

  test('descarte durante a busca não notifica nem quebra', () async {
    final viewModel = build();
    viewModel.setQuery('x');
    viewModel.dispose();

    await Future<void>.delayed(
      tripSearchDebounce + const Duration(milliseconds: 50),
    );

    expect(trips.listCalls, isEmpty);
  });
}
