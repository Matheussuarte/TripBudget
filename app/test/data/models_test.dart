import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/data/models/auth_session.dart';
import 'package:tripbudget_app/data/models/civil_date.dart';
import 'package:tripbudget_app/data/models/expense.dart';
import 'package:tripbudget_app/data/models/financial_summary.dart';
import 'package:tripbudget_app/data/models/trip.dart';

void main() {
  group('datas civis', () {
    test('lê e formata YYYY-MM-DD sem deslocar o dia', () {
      final date = parseCivilDate('2026-12-10');
      expect(date, DateTime(2026, 12, 10));
      expect(formatCivilDate(date), '2026-12-10');
    });

    test('rejeita data inexistente e formato errado', () {
      expect(() => parseCivilDate('2027-02-29'), throwsFormatException);
      expect(() => parseCivilDate('10/12/2026'), throwsFormatException);
    });
  });

  group('Trip', () {
    test('lê o exemplo de resposta do contrato', () {
      final trip = Trip.fromJson({
        'id': 'trip_0001',
        'name': 'Férias do Rio',
        'destination': 'Rio de Janeiro, RJ',
        'startDate': '2026-12-10',
        'endDate': '2026-12-20',
        'budget': 5000,
        'category': 'leisure',
        'description': null,
        'status': 'upcoming',
        'totalSpent': 0,
        'available': 5000,
        'usedPercentage': 0,
      });

      expect(trip.category, TripCategory.leisure);
      expect(trip.category.label, 'Viagem a lazer');
      expect(trip.status, TripStatus.upcoming);
      expect(trip.budget, 5000.0);
      expect(trip.startDate, DateTime(2026, 12, 10));
      expect(trip.description, isNull);
    });

    test('categoria desconhecida é erro de formato', () {
      expect(
        () => Trip.fromJson({
          'id': 'trip_0009',
          'name': 'x',
          'destination': 'y',
          'startDate': '2026-12-10',
          'endDate': '2026-12-20',
          'budget': 1,
          'category': 'family',
          'description': null,
          'status': 'upcoming',
          'totalSpent': 0,
          'available': 1,
          'usedPercentage': 0,
        }),
        throwsFormatException,
      );
    });

    test('TripDraft serializa só campos editáveis', () {
      final json = TripDraft(
        name: 'Congresso',
        destination: 'São Paulo, SP',
        startDate: DateTime(2026, 10, 5),
        endDate: DateTime(2026, 10, 8),
        budget: 3200,
        category: TripCategory.business,
      ).toJson();

      expect(json, {
        'name': 'Congresso',
        'destination': 'São Paulo, SP',
        'startDate': '2026-10-05',
        'endDate': '2026-10-08',
        'budget': 3200.0,
        'category': 'business',
        'description': null,
      });
    });
  });

  group('Expense', () {
    test('lê despesa com tripName e categoria Lazer', () {
      final expense = Expense.fromJson({
        'id': 'exp_0007',
        'tripId': 'trip_0004',
        'tripName': 'Viagem à praia',
        'description': 'Passeio de barco',
        'amount': 320,
        'category': 'leisure',
        'date': '2026-11-28',
        'notes': null,
      });

      expect(expense.tripName, 'Viagem à praia');
      expect(expense.category, ExpenseCategory.leisure);
      expect(expense.category.label, 'Lazer');
      expect(expense.amount, 320.0);
    });

    test('ExpenseDraft serializa o código da categoria e a data civil', () {
      final json = ExpenseDraft(
        tripId: 'trip_0001',
        description: 'Jantar',
        amount: 80.5,
        category: ExpenseCategory.food,
        date: DateTime(2026, 11, 30),
      ).toJson();

      expect(json['category'], 'food');
      expect(json['date'], '2026-11-30');
      expect(json.containsKey('tripName'), isFalse);
    });

    test('rótulos de despesa seguem o contrato', () {
      expect(ExpenseCategory.values.map((c) => c.label), [
        'Alimentação',
        'Transporte',
        'Hospedagem',
        'Lazer',
      ]);
    });
  });

  test('AuthSession lê token e usuário sem senha', () {
    final session = AuthSession.fromJson({
      'token': 'tok_exemplo',
      'user': {'id': 'user_0001', 'name': 'Ana', 'email': 'ana@tripbudget.dev'},
    });

    expect(session.token, 'tok_exemplo');
    expect(session.user.email, 'ana@tripbudget.dev');
  });

  test('FinancialSummary lê os totais do contrato', () {
    final summary = FinancialSummary.fromJson({
      'totalBudget': 5000,
      'totalSpent': 1200,
      'available': 3800,
      'usedPercentage': 24,
      'tripCount': 1,
      'expenseCount': 1,
    });

    expect(summary.available, 3800.0);
    expect(summary.usedPercentage, 24.0);
    expect(summary.tripCount, 1);
  });
}
