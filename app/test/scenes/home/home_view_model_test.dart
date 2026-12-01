import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/navigation/app_coordinator.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/core/session/session_controller.dart';
import 'package:tripbudget_app/data/models/auth_session.dart';
import 'package:tripbudget_app/data/models/user_profile.dart';
import 'package:tripbudget_app/scenes/home/home_view_model.dart';

import '../../fakes/fakes.dart';
import '../login/fake_auth_repository.dart';

void main() {
  setUpAll(initTestLocales);

  late FakeTripRepository trips;
  late FakeSummaryRepository summary;
  late FakeAuthRepository auth;
  late SessionController session;
  late FakeCoordinator coordinator;

  HomeViewModel build() => HomeViewModel(
    summaryRepository: summary,
    tripRepository: trips,
    authRepository: auth,
    session: session,
    coordinator: coordinator,
  );

  setUp(() {
    trips = FakeTripRepository();
    summary = FakeSummaryRepository();
    auth = FakeAuthRepository();
    session = SessionController()
      ..start(
        const AuthSession(
          token: 'tok',
          user: UserProfile(id: 'user_0001', name: 'Ana', email: 'a@b.c'),
        ),
      );
    coordinator = FakeCoordinator();
  });

  test('carrega resumo e viagens', () async {
    trips.trips = [makeTrip(id: 'trip_0001'), makeTrip(id: 'trip_0002')];
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.summary!.totalSpent, 1200);
    expect(viewModel.hasTrips, isTrue);
    expect(viewModel.recentTrips, hasLength(2));
  });

  test('a Home mostra no máximo três viagens recentes', () async {
    trips.trips = [for (var i = 1; i <= 5; i++) makeTrip(id: 'trip_000$i')];
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.recentTrips, hasLength(homeTripLimit));
  });

  test('sem viagens o estado é pronto e a lista vem vazia', () async {
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.hasTrips, isFalse);
  });

  test('falha no resumo vira estado de erro com a mensagem', () async {
    summary.nextFailure = const AppFailure(FailureKind.server);
    final viewModel = build();

    await viewModel.load();

    expect(viewModel.state, LoadState.failure);
    expect(
      viewModel.errorMessage,
      'Erro interno no servidor. Tente novamente.',
    );
  });

  test('logout chama a API e encerra a sessão localmente', () async {
    final viewModel = build();

    await viewModel.logout();

    expect(session.isSignedIn, isFalse);
    expect(session.lastEndReason, SessionEndReason.loggedOut);
  });

  test('logout encerra a sessão mesmo quando a API falha por rede', () async {
    final failingAuth = _LogoutFailingAuth();
    final viewModel = HomeViewModel(
      summaryRepository: summary,
      tripRepository: trips,
      authRepository: failingAuth,
      session: session,
      coordinator: coordinator,
    );

    await viewModel.logout();

    expect(failingAuth.logoutCalls, 1);
    expect(session.isSignedIn, isFalse);
  });

  test('ações de navegação delegam ao coordinator', () async {
    trips.trips = [makeTrip()];
    final viewModel = build();
    await viewModel.load();

    await viewModel.openTrip('trip_0001');
    await viewModel.openNewTrip();
    viewModel.openAllTrips();

    expect(coordinator.openedTrips, ['trip_0001']);
    expect(coordinator.openedTripForms, [null]);
    expect(coordinator.selectedTabs, [AppTab.trips]);
  });
}

/// Autenticação em que o logout sempre falha por rede.
class _LogoutFailingAuth extends FakeAuthRepository {
  int logoutCalls = 0;

  @override
  Future<Result<void>> logout() async {
    logoutCalls++;
    return const Failure<void>(AppFailure(FailureKind.network));
  }
}
