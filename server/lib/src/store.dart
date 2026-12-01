import 'dart:math';

import 'models.dart';
import 'seed.dart';

/// Dados de uma sessão: cópia exclusiva do seed do usuário logado.
class SessionData {
  SessionData({
    required this.user,
    required List<Trip> trips,
    required List<Expense> expenses,
    required int nextTripNumber,
    required int nextExpenseNumber,
  }) : trips = List.of(trips),
       expenses = List.of(expenses),
       _nextTrip = nextTripNumber,
       _nextExpense = nextExpenseNumber;

  /// Copia os dados do [seedUser]. Alterações nunca chegam ao seed.
  factory SessionData.fromSeed(
    SeedUser seedUser, {
    required int nextTripNumber,
    required int nextExpenseNumber,
  }) {
    return SessionData(
      user: seedUser.profile,
      trips: seedUser.trips,
      expenses: seedUser.expenses,
      nextTripNumber: nextTripNumber,
      nextExpenseNumber: nextExpenseNumber,
    );
  }

  final UserProfile user;
  final List<Trip> trips;
  final List<Expense> expenses;

  int _nextTrip;
  int _nextExpense;

  /// IDs são monotônicos na sessão: nunca reutilizados após exclusão.
  String nextTripId() => 'trip_${_pad(_nextTrip++)}';

  String nextExpenseId() => 'exp_${_pad(_nextExpense++)}';

  Trip? findTrip(String id) {
    for (final trip in trips) {
      if (trip.id == id) {
        return trip;
      }
    }
    return null;
  }

  Expense? findExpense(String id) {
    for (final expense in expenses) {
      if (expense.id == id) {
        return expense;
      }
    }
    return null;
  }

  int spentCentsFor(String tripId) {
    var total = 0;
    for (final expense in expenses) {
      if (expense.tripId == tripId) {
        total += expense.amountCents;
      }
    }
    return total;
  }

  int get totalSpentCents =>
      expenses.fold(0, (total, expense) => total + expense.amountCents);

  int get totalBudgetCents =>
      trips.fold(0, (total, trip) => total + trip.budgetCents);

  void addTrip(Trip trip) => trips.add(trip);

  void replaceTrip(Trip trip) {
    final index = trips.indexWhere((item) => item.id == trip.id);
    trips[index] = trip;
  }

  /// Remove a viagem e todas as despesas vinculadas em uma operação (RN11).
  void removeTrip(String id) {
    trips.removeWhere((trip) => trip.id == id);
    expenses.removeWhere((expense) => expense.tripId == id);
  }

  void addExpense(Expense expense) => expenses.add(expense);

  void replaceExpense(Expense expense) {
    final index = expenses.indexWhere((item) => item.id == expense.id);
    expenses[index] = expense;
  }

  void removeExpense(String id) {
    expenses.removeWhere((expense) => expense.id == id);
  }

  static String _pad(int number) => number.toString().padLeft(4, '0');
}

/// Guarda as sessões ativas, uma por token opaco.
class SessionStore {
  SessionStore(this.seed, {Random? random})
    : _random = random ?? Random.secure();

  final Seed seed;
  final Random _random;
  final Map<String, SessionData> _sessions = {};

  int get activeSessions => _sessions.length;

  /// Valida as credenciais e abre uma sessão com cópia do seed.
  /// Devolve o token ou `null` se as credenciais forem inválidas.
  String? login(String email, String password) {
    final user = seed.findByEmail(email);
    if (user == null || user.password != password) {
      return null;
    }
    final token = _newToken();
    _sessions[token] = _fresh(user);
    return token;
  }

  SessionData? find(String token) => _sessions[token];

  /// Remove a sessão; o token deixa de valer e os dados são descartados.
  void logout(String token) => _sessions.remove(token);

  SessionData _fresh(SeedUser user) => SessionData.fromSeed(
    user,
    nextTripNumber: seed.maxTripNumber + 1,
    nextExpenseNumber: seed.maxExpenseNumber + 1,
  );

  String _newToken() {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final buffer = StringBuffer('tok_');
    for (var i = 0; i < 32; i++) {
      buffer.write(alphabet[_random.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }
}
