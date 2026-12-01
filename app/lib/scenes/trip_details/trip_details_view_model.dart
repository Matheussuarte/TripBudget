import 'package:flutter/foundation.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../core/presentation/load_state.dart';
import '../../core/presentation/safe_notifier.dart';
import '../../core/result.dart';
import '../../data/models/expense.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/trip_repository.dart';

class TripDetailsViewModel extends ChangeNotifier with SafeNotifier {
  TripDetailsViewModel({
    required this.tripId,
    required this.tripRepository,
    required this.expenseRepository,
    required this.coordinator,
  });

  final String tripId;
  final TripRepository tripRepository;
  final ExpenseRepository expenseRepository;
  final AppCoordinator coordinator;

  LoadState _state = LoadState.loading;
  Trip? _trip;
  List<Expense> _expenses = const [];
  ExpenseCategory? _categoryFilter;
  String? _errorMessage;
  bool _deleting = false;
  int _latestRequest = 0;

  LoadState get state => _state;
  Trip? get trip => _trip;
  List<Expense> get expenses => _expenses;
  ExpenseCategory? get categoryFilter => _categoryFilter;
  String? get errorMessage => _errorMessage;
  bool get deleting => _deleting;
  bool get hasActiveFilter => _categoryFilter != null;

  Future<void> load() async {
    final request = ++_latestRequest;
    _state = LoadState.loading;
    _errorMessage = null;
    safeNotify();

    final tripResult = await tripRepository.get(tripId);
    if (isDisposed || request != _latestRequest) {
      return;
    }
    final expensesResult = await expenseRepository.list(
      tripId: tripId,
      category: _categoryFilter,
    );
    if (isDisposed || request != _latestRequest) {
      return;
    }

    switch ((tripResult, expensesResult)) {
      case (Success(:final value), Success(value: final expenses)):
        _trip = value;
        _expenses = expenses;
        _state = LoadState.ready;
      case (Failure(:final failure), _) || (_, Failure(:final failure)):
        _state = LoadState.failure;
        _errorMessage = failure.message;
    }
    safeNotify();
  }

  void selectCategory(ExpenseCategory? category) {
    if (category == _categoryFilter) {
      return;
    }
    _categoryFilter = category;
    load();
  }

  Future<void> editTrip() async {
    // Salvar já incrementa dataVersion na origem; aqui só recarrega esta tela.
    final saved = await coordinator.openTripForm(tripId: tripId);
    if (saved) {
      await load();
    }
  }

  Future<void> addExpense() async {
    final saved = await coordinator.openExpenseForm(tripId: tripId);
    if (saved) {
      await load();
    }
  }

  Future<void> openExpense(String expenseId) async {
    final changed = await coordinator.openExpenseForm(expenseId: expenseId);
    if (changed) {
      await load();
    }
  }

  /// Exclui a viagem e fecha a tela. Chamado somente após confirmação na View.
  Future<void> deleteTrip() async {
    if (_deleting) {
      return;
    }
    _deleting = true;
    _errorMessage = null;
    safeNotify();

    try {
      final result = await tripRepository.delete(tripId);
      if (isDisposed) {
        return;
      }
      switch (result) {
        case Success():
          coordinator.dismiss(true);
        case Failure(:final failure):
          _errorMessage = failure.message;
      }
    } finally {
      _deleting = false;
      safeNotify();
    }
  }

  /// Fecha a tela. Alterações já atualizaram a origem ao serem salvas.
  void close() => coordinator.dismiss();
}
