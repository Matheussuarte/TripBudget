import 'package:intl/date_symbol_data_local.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/navigation/app_coordinator.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/data/models/expense.dart';
import 'package:tripbudget_app/data/models/financial_summary.dart';
import 'package:tripbudget_app/data/models/trip.dart';
import 'package:tripbudget_app/data/repositories/expense_repository.dart';
import 'package:tripbudget_app/data/repositories/summary_repository.dart';
import 'package:tripbudget_app/data/repositories/trip_repository.dart';

Map<String, dynamic> tripJson({
  String id = 'trip_0001',
  String name = 'Férias do Rio',
  String destination = 'Rio de Janeiro, RJ',
  String startDate = '2026-12-10',
  String endDate = '2026-12-20',
  num budget = 5000,
  String category = 'leisure',
  String status = 'upcoming',
  num totalSpent = 0,
  num usedPercentage = 0,
}) => {
  'id': id,
  'name': name,
  'destination': destination,
  'startDate': startDate,
  'endDate': endDate,
  'budget': budget,
  'category': category,
  'description': null,
  'status': status,
  'totalSpent': totalSpent,
  'available': budget - totalSpent,
  'usedPercentage': usedPercentage,
};

Trip makeTrip({String id = 'trip_0001', String name = 'Férias do Rio'}) =>
    Trip.fromJson(tripJson(id: id, name: name));

Expense makeExpense({
  String id = 'exp_0001',
  String tripId = 'trip_0001',
  String description = 'Hospedagem',
  num amount = 1200,
  String category = 'accommodation',
  String date = '2026-12-10',
}) => Expense.fromJson({
  'id': id,
  'tripId': tripId,
  'tripName': 'Férias do Rio',
  'description': description,
  'amount': amount,
  'category': category,
  'date': date,
  'notes': null,
});

/// Viagens em memória. Falhas são programadas por [nextFailure].
class FakeTripRepository implements TripRepository {
  List<Trip> trips = [];
  AppFailure? nextFailure;
  final List<({TripStatus? status, String? query, TripCategory? category})>
  listCalls = [];
  final List<TripDraft> created = [];
  final List<(String, TripDraft)> updated = [];
  final List<String> deleted = [];
  Completer<void>? gate;

  @override
  Future<Result<List<Trip>>> list({
    TripStatus? status,
    TripCategory? category,
    String? query,
  }) async {
    listCalls.add((status: status, query: query, category: category));
    if (gate != null) {
      await gate!.future;
    }
    if (nextFailure != null) {
      return Failure<List<Trip>>(nextFailure!);
    }
    return Success<List<Trip>>(List.of(trips));
  }

  @override
  Future<Result<Trip>> get(String id) async {
    if (nextFailure != null) {
      return Failure<Trip>(nextFailure!);
    }
    return Success<Trip>(trips.firstWhere((t) => t.id == id));
  }

  @override
  Future<Result<Trip>> create(TripDraft draft) async {
    created.add(draft);
    if (nextFailure != null) {
      return Failure<Trip>(nextFailure!);
    }
    final trip = Trip.fromJson(
      tripJson(
        id: 'trip_new',
        name: draft.name,
        destination: draft.destination,
        startDate: formatDraftDate(draft.startDate),
        endDate: formatDraftDate(draft.endDate),
        budget: draft.budget,
        category: draft.category.code,
      ),
    );
    trips = [...trips, trip];
    return Success<Trip>(trip);
  }

  @override
  Future<Result<Trip>> update(String id, TripDraft draft) async {
    updated.add((id, draft));
    if (nextFailure != null) {
      return Failure<Trip>(nextFailure!);
    }
    return Success<Trip>(makeTrip(id: id, name: draft.name));
  }

  @override
  Future<Result<void>> delete(String id) async {
    deleted.add(id);
    if (nextFailure != null) {
      return Failure<void>(nextFailure!);
    }
    trips = trips.where((t) => t.id != id).toList();
    return Success<void>(null);
  }
}

class FakeExpenseRepository implements ExpenseRepository {
  List<Expense> expenses = [];
  AppFailure? nextFailure;
  final List<({String? tripId, ExpenseCategory? category, String? query})>
  listCalls = [];
  final List<ExpenseDraft> created = [];
  final List<(String, ExpenseDraft)> updated = [];
  final List<String> deleted = [];
  Completer<void>? gate;

  @override
  Future<Result<List<Expense>>> list({
    String? tripId,
    ExpenseCategory? category,
    String? query,
  }) async {
    listCalls.add((tripId: tripId, category: category, query: query));
    if (gate != null) {
      await gate!.future;
    }
    if (nextFailure != null) {
      return Failure<List<Expense>>(nextFailure!);
    }
    return Success<List<Expense>>(
      expenses
          .where((e) => tripId == null || e.tripId == tripId)
          .where((e) => category == null || e.category == category)
          .toList(),
    );
  }

  @override
  Future<Result<Expense>> get(String id) async {
    if (nextFailure != null) {
      return Failure<Expense>(nextFailure!);
    }
    return Success<Expense>(expenses.firstWhere((e) => e.id == id));
  }

  @override
  Future<Result<Expense>> create(ExpenseDraft draft) async {
    created.add(draft);
    if (nextFailure != null) {
      return Failure<Expense>(nextFailure!);
    }
    return Success<Expense>(makeExpense(id: 'exp_new', tripId: draft.tripId));
  }

  @override
  Future<Result<Expense>> update(String id, ExpenseDraft draft) async {
    updated.add((id, draft));
    if (nextFailure != null) {
      return Failure<Expense>(nextFailure!);
    }
    return Success<Expense>(makeExpense(id: id, tripId: draft.tripId));
  }

  @override
  Future<Result<void>> delete(String id) async {
    deleted.add(id);
    if (nextFailure != null) {
      return Failure<void>(nextFailure!);
    }
    expenses = expenses.where((e) => e.id != id).toList();
    return Success<void>(null);
  }
}

class FakeSummaryRepository implements SummaryRepository {
  FinancialSummary summary = const FinancialSummary(
    totalBudget: 5000,
    totalSpent: 1200,
    available: 3800,
    usedPercentage: 24,
    tripCount: 1,
    expenseCount: 1,
  );
  AppFailure? nextFailure;
  int loads = 0;

  @override
  Future<Result<FinancialSummary>> load() async {
    loads++;
    if (nextFailure != null) {
      return Failure<FinancialSummary>(nextFailure!);
    }
    return Success<FinancialSummary>(summary);
  }
}

/// Coordinator que registra os pedidos de navegação e devolve respostas programadas.
class FakeCoordinator implements AppCoordinator {
  final ValueNotifier<AppTab> _tab = ValueNotifier(AppTab.home);
  final ValueNotifier<int> _version = ValueNotifier(0);

  final List<AppTab> selectedTabs = [];
  final List<String> openedTrips = [];
  final List<String?> openedTripForms = [];
  final List<({String? expenseId, String? tripId})> openedExpenseForms = [];
  final List<bool> dismissals = [];

  /// Simula uma alteração de dados, como o salvamento de um formulário faz.
  void bumpDataVersion() => _version.value++;

  bool tripDetailsResult = false;
  bool tripFormResult = false;
  bool expenseFormResult = false;

  @override
  ValueListenable<AppTab> get tab => _tab;

  @override
  ValueListenable<int> get dataVersion => _version;

  @override
  Widget buildTab(AppTab tab) => const SizedBox.shrink();

  @override
  void selectTab(AppTab tab) {
    selectedTabs.add(tab);
    _tab.value = tab;
  }

  @override
  Future<bool> openTripDetails(String tripId) async {
    openedTrips.add(tripId);
    return tripDetailsResult;
  }

  @override
  Future<bool> openTripForm({String? tripId}) async {
    openedTripForms.add(tripId);
    return tripFormResult;
  }

  @override
  Future<bool> openExpenseForm({String? expenseId, String? tripId}) async {
    openedExpenseForms.add((expenseId: expenseId, tripId: tripId));
    return expenseFormResult;
  }

  @override
  void dismiss([bool result = false]) {
    dismissals.add(result);
  }
}

String formatDraftDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Carrega os dados de locale pt-BR usados por formatação de datas e valores.
Future<void> initTestLocales() => initializeDateFormatting('pt_BR');
