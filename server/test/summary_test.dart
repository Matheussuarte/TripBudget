import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test(
    'resumo do seed de Ana confere com os totais calculados à mão',
    () async {
      final api = TestApi();
      final token = await api.login();
      final response = await api.send('GET', '/summary', token: token);
      expect(response.statusCode, 200);
      expect(await decode(response), {
        'totalBudget': 11000,
        'totalSpent': 6135,
        'available': 4865,
        'usedPercentage': 55.77,
        'tripCount': 4,
        'expenseCount': 8,
      });
    },
  );

  test('usuário sem viagens recebe zeros', () async {
    final api = TestApi();
    final token = await api.login(
      email: 'bruno@tripbudget.dev',
      password: '123456',
    );
    final response = await api.send('GET', '/summary', token: token);
    expect(await decode(response), {
      'totalBudget': 0,
      'totalSpent': 0,
      'available': 0,
      'usedPercentage': 0,
      'tripCount': 0,
      'expenseCount': 0,
    });
  });

  test('resumo é atualizado após criar despesa', () async {
    final api = TestApi();
    final token = await api.login();
    await api.send(
      'POST',
      '/despesas',
      body: expensePayload('trip_0001', {'amount': 300}),
      token: token,
    );
    final json = await decode(await api.send('GET', '/summary', token: token));
    expect(json['totalSpent'], 6435);
    expect(json['available'], 4565);
    expect(json['expenseCount'], 9);
  });

  test(
    'percentual pode ultrapassar 100% quando o orçamento é excedido',
    () async {
      final api = TestApi();
      final token = await api.login();
      // trip_0003 tem orçamento 1800 e gasto 1900 (RN06).
      final trip = await decode(
        await api.send('GET', '/viagens/trip_0003', token: token),
      );
      expect(trip['available'], -100);
      expect(trip['usedPercentage'], greaterThan(100));
    },
  );

  test('resumo não aceita filtros', () async {
    final api = TestApi();
    final token = await api.login();
    final response = await api.send(
      'GET',
      '/summary?tripId=trip_0001',
      token: token,
    );
    expect(response.statusCode, 422);
  });

  test('status das viagens respeita limites inclusivos de data', () async {
    // Hoje = data de início: viagem está em andamento.
    final onStart = TestApi(clock: () => DateTime.utc(2026, 12, 10, 15));
    var token = await onStart.login();
    var trip = await decode(
      await onStart.send('GET', '/viagens/trip_0001', token: token),
    );
    expect(trip['status'], 'inProgress');

    // Hoje = data de término: ainda em andamento.
    final onEnd = TestApi(clock: () => DateTime.utc(2026, 12, 20, 15));
    token = await onEnd.login();
    trip = await decode(
      await onEnd.send('GET', '/viagens/trip_0001', token: token),
    );
    expect(trip['status'], 'inProgress');

    // Um dia depois do término: concluída.
    final afterEnd = TestApi(clock: () => DateTime.utc(2026, 12, 21, 15));
    token = await afterEnd.login();
    trip = await decode(
      await afterEnd.send('GET', '/viagens/trip_0001', token: token),
    );
    expect(trip['status'], 'completed');
  });

  test('data de Palmas usa UTC-03:00 mesmo com UTC já no dia seguinte', () async {
    // 02:00 UTC de 11/12 ainda é 10/12 às 23:00 em Palmas: viagem começa hoje.
    final api = TestApi(clock: () => DateTime.utc(2026, 12, 11, 2));
    final token = await api.login();
    final trip = await decode(
      await api.send('GET', '/viagens/trip_0001', token: token),
    );
    expect(trip['status'], 'inProgress');
  });
}
