import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/presentation/load_state.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/core/session/session_controller.dart';
import 'package:tripbudget_app/data/models/financial_summary.dart';
import 'package:tripbudget_app/scenes/home/home_view_model.dart';

import '../../fakes/fakes.dart';
import '../login/fake_auth_repository.dart';

/// Resumo cujas respostas o teste controla manualmente, para simular ordem invertida.
class _ControlledSummaryRepository extends FakeSummaryRepository {
  final List<Completer<Result<FinancialSummary>>> pending = [];

  @override
  Future<Result<FinancialSummary>> load() {
    final completer = Completer<Result<FinancialSummary>>();
    pending.add(completer);
    return completer.future;
  }
}

void main() {
  setUpAll(initTestLocales);

  test('resposta antiga da Home não sobrescreve a mais recente', () async {
    final summary = _ControlledSummaryRepository();
    final viewModel = HomeViewModel(
      summaryRepository: summary,
      tripRepository: FakeTripRepository(),
      authRepository: FakeAuthRepository(),
      session: SessionController(),
      coordinator: FakeCoordinator(),
    );
    const newer = FinancialSummary(
      totalBudget: 5000,
      totalSpent: 2000,
      available: 3000,
      usedPercentage: 40,
      tripCount: 1,
      expenseCount: 2,
    );

    final first = viewModel.load();
    final second = viewModel.load();

    // A segunda requisição responde primeiro; a primeira chega depois, com falha.
    summary.pending[1].complete(Success<FinancialSummary>(newer));
    await second;
    summary.pending[0].complete(
      Failure<FinancialSummary>(const AppFailure(FailureKind.network)),
    );
    await first;

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.summary?.totalSpent, newer.totalSpent);
  });
}
