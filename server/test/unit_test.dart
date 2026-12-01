import 'package:test/test.dart';
import 'package:tripbudget_server/tripbudget_server.dart';
import 'package:tripbudget_server/src/civil_date.dart';
import 'package:tripbudget_server/src/money.dart';
import 'package:tripbudget_server/src/validation.dart';

import 'helpers.dart';

void main() {
  group('money', () {
    test('converte valores com até duas casas em centavos', () {
      expect(amountToCents(118.58), 11858);
      expect(amountToCents(5000), 500000);
      expect(amountToCents(0.01), 1);
    });

    test('rejeita zero, negativos, não finitos e três casas', () {
      expect(amountToCents(0), isNull);
      expect(amountToCents(-1), isNull);
      expect(amountToCents(double.nan), isNull);
      expect(amountToCents(double.infinity), isNull);
      expect(amountToCents(1.005), isNull);
      expect(amountToCents('10'), isNull);
    });

    test('percentual arredonda a duas casas e é zero sem orçamento', () {
      expect(usedPercentageOf(6135, 11000), 55.77);
      expect(usedPercentageOf(1200, 0), 0);
      expect(usedPercentageOf(1900, 1800), closeTo(105.56, 0.001));
    });
  });

  group('datas civis', () {
    test('aceita apenas YYYY-MM-DD real', () {
      expect(parseCivilDate('2028-02-29'), isNotNull);
      expect(parseCivilDate('2027-02-29'), isNull);
      expect(parseCivilDate('2026-13-01'), isNull);
      expect(parseCivilDate('2026-1-01'), isNull);
      expect(parseCivilDate('2026-12-10T00:00:00Z'), isNull);
      expect(parseCivilDate(null), isNull);
    });

    test('formata sem deslocar o dia por fuso', () {
      final date = parseCivilDate('2026-12-10')!;
      expect(formatCivilDate(date), '2026-12-10');
    });

    test('hoje em Palmas considera UTC-03:00', () {
      expect(
        civilTodayInPalmas(() => DateTime.utc(2026, 12, 11, 2)),
        DateTime(2026, 12, 10),
      );
      expect(
        civilTodayInPalmas(() => DateTime.utc(2026, 12, 11, 4)),
        DateTime(2026, 12, 11),
      );
    });
  });

  group('validação de consultas', () {
    test('query vazia é válida', () {
      expect(validateTripQuery({}), isEmpty);
      expect(validateExpenseQuery({}), isEmpty);
    });

    test('filtros desconhecidos são apontados pelo nome', () {
      expect(validateTripQuery({'sort': 'x'}).keys, ['sort']);
    });
  });

  group('seed', () {
    test('carrega dois usuários fictícios com ids únicos', () {
      final seed = loadSeed();
      expect(seed.users, hasLength(2));
      final ids = seed.users.expand((u) => u.trips.map((t) => t.id)).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('Bruno não tem viagens, para testar estados vazios', () {
      final bruno = loadSeed().findByEmail('bruno@tripbudget.dev')!;
      expect(bruno.trips, isEmpty);
      expect(bruno.expenses, isEmpty);
    });

    test('contadores de id partem do maior número do seed', () {
      final seed = loadSeed();
      expect(seed.maxTripNumber, 4);
      expect(seed.maxExpenseNumber, 8);
    });

    test('todas as despesas do seed apontam para viagens do mesmo usuário', () {
      for (final user in loadSeed().users) {
        final tripIds = user.trips.map((t) => t.id).toSet();
        for (final expense in user.expenses) {
          expect(tripIds, contains(expense.tripId));
        }
      }
    });
  });

  group('isolamento de sessão', () {
    test('SessionData copia listas e não altera o seed', () {
      final seed = loadSeed();
      final store = SessionStore(seed);
      final token = store.login('ana@tripbudget.dev', '123456')!;
      final session = store.find(token)!;

      session.removeTrip('trip_0001');
      session.addTrip(Trip.fromJson(tripPayload(), id: session.nextTripId()));

      expect(session.trips, hasLength(4));
      expect(seed.findByEmail('ana@tripbudget.dev')!.trips, hasLength(4));
      expect(
        seed.findByEmail('ana@tripbudget.dev')!.trips.first.id,
        'trip_0001',
      );
    });
  });
}
