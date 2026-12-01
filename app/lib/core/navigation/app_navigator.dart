import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/summary_repository.dart';
import '../../data/repositories/trip_repository.dart';
import '../../scenes/expense_form/expense_form_factory.dart';
import '../../scenes/expenses/expenses_factory.dart';
import '../../scenes/home/home_factory.dart';
import '../../scenes/trip_details/trip_details_factory.dart';
import '../../scenes/trip_form/trip_form_factory.dart';
import '../../scenes/trips/trips_factory.dart';
import '../session/session_controller.dart';
import 'app_coordinator.dart';

/// Implementação do [AppCoordinator] sobre o Navigator da aplicação.
///
/// Monta as Scenes com as dependências recebidas da raiz. Ao perder a sessão,
/// fecha todas as telas empilhadas para que o Login apareça.
class AppNavigator implements AppCoordinator {
  AppNavigator({
    required this.session,
    required this.authRepository,
    required this.tripRepository,
    required this.expenseRepository,
    required this.summaryRepository,
  }) {
    session.addListener(_onSessionChanged);
  }

  final SessionController session;
  final AuthRepository authRepository;
  final TripRepository tripRepository;
  final ExpenseRepository expenseRepository;
  final SummaryRepository summaryRepository;

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final ValueNotifier<AppTab> _tab = ValueNotifier(AppTab.home);
  final ValueNotifier<int> _dataVersion = ValueNotifier(0);

  NavigatorState? get _navigator => navigatorKey.currentState;

  @override
  ValueListenable<AppTab> get tab => _tab;

  @override
  ValueListenable<int> get dataVersion => _dataVersion;

  @override
  Widget buildTab(AppTab tab) => switch (tab) {
    AppTab.home => HomeFactory.make(
      summaryRepository: summaryRepository,
      tripRepository: tripRepository,
      authRepository: authRepository,
      session: session,
      coordinator: this,
    ),
    AppTab.trips => TripsFactory.make(
      tripRepository: tripRepository,
      coordinator: this,
    ),
    AppTab.expenses => ExpensesFactory.make(
      expenseRepository: expenseRepository,
      summaryRepository: summaryRepository,
      coordinator: this,
    ),
  };

  @override
  void selectTab(AppTab tab) {
    _tab.value = tab;
  }

  @override
  Future<bool> openTripDetails(String tripId) async {
    final changed = await _push<bool>(
      TripDetailsFactory.make(
        tripId: tripId,
        tripRepository: tripRepository,
        expenseRepository: expenseRepository,
        coordinator: this,
      ),
    );
    return _finishChange(changed == true);
  }

  @override
  Future<bool> openTripForm({String? tripId}) async {
    final saved = await _push<bool>(
      TripFormFactory.make(
        tripId: tripId,
        tripRepository: tripRepository,
        coordinator: this,
      ),
    );
    return _finishChange(saved == true);
  }

  @override
  Future<bool> openExpenseForm({String? expenseId, String? tripId}) async {
    final changed = await _push<bool>(
      ExpenseFormFactory.make(
        expenseId: expenseId,
        presetTripId: tripId,
        tripRepository: tripRepository,
        expenseRepository: expenseRepository,
        coordinator: this,
      ),
    );
    return _finishChange(changed == true);
  }

  @override
  void dismiss([bool result = false]) {
    _navigator?.pop(result);
  }

  Future<T?> _push<T>(Widget page) async {
    final navigator = _navigator;
    if (navigator == null) {
      return null;
    }
    return navigator.push<T>(MaterialPageRoute<T>(builder: (_) => page));
  }

  bool _finishChange(bool changed) {
    if (changed) {
      _dataVersion.value++;
    }
    return changed;
  }

  void _onSessionChanged() {
    if (session.isSignedIn) {
      return;
    }
    _tab.value = AppTab.home;
    _navigator?.popUntil((route) => route.isFirst);
  }

  void dispose() {
    session.removeListener(_onSessionChanged);
    _tab.dispose();
    _dataVersion.dispose();
  }
}
