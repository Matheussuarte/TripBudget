import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/navigation/app_coordinator.dart';
import '../../core/presentation/load_state.dart';
import '../../core/presentation/safe_notifier.dart';
import '../../core/result.dart';
import '../../data/models/expense.dart';
import '../../data/models/financial_summary.dart';
import '../../data/repositories/expense_repository.dart';
import '../../data/repositories/summary_repository.dart';

/// Tempo de espera após digitar antes de consultar a API.
const expenseSearchDebounce = Duration(milliseconds: 300);

class ExpensesViewModel extends ChangeNotifier with SafeNotifier {
  ExpensesViewModel({
    required this.expenseRepository,
    required this.summaryRepository,
    required this.coordinator,
  }) {
    // Alterações de dados recarregam a lista sem perder busca e filtros.
    coordinator.dataVersion.addListener(_onDataChanged);
  }

  void _onDataChanged() => load();

  final ExpenseRepository expenseRepository;
  final SummaryRepository summaryRepository;
  final AppCoordinator coordinator;

  LoadState _state = LoadState.loading;
  List<Expense> _expenses = const [];
  FinancialSummary? _summary;
  String? _errorMessage;
  String _query = '';
  ExpenseCategory? _category;
  int _latestRequest = 0;
  Timer? _debounce;

  LoadState get state => _state;
  List<Expense> get expenses => _expenses;

  /// Total geral da sessão, sem filtros (contrato §4).
  FinancialSummary? get summary => _summary;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  ExpenseCategory? get category => _category;

  bool get hasActiveFilter => _category != null || _query.trim().isNotEmpty;

  Future<void> load() async {
    final request = ++_latestRequest;
    _state = LoadState.loading;
    _errorMessage = null;
    safeNotify();

    final expensesResult = await expenseRepository.list(
      category: _category,
      query: _query,
    );
    if (isDisposed || request != _latestRequest) {
      return;
    }
    final summaryResult = await summaryRepository.load();
    if (isDisposed || request != _latestRequest) {
      return;
    }

    switch ((expensesResult, summaryResult)) {
      case (Success(:final value), Success(value: final summary)):
        _expenses = value;
        _summary = summary;
        _state = LoadState.ready;
      case (Failure(:final failure), _) || (_, Failure(:final failure)):
        _state = LoadState.failure;
        _errorMessage = failure.message;
    }
    safeNotify();
  }

  void setQuery(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(expenseSearchDebounce, load);
    safeNotify();
  }

  void selectCategory(ExpenseCategory? category) {
    if (category == _category) {
      return;
    }
    _category = category;
    load();
  }

  Future<void> openExpense(String expenseId) async {
    await coordinator.openExpenseForm(expenseId: expenseId);
  }

  Future<void> openNewExpense() async {
    await coordinator.openExpenseForm();
  }

  @override
  void dispose() {
    coordinator.dataVersion.removeListener(_onDataChanged);
    _debounce?.cancel();
    super.dispose();
  }
}
