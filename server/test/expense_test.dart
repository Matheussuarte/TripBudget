import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late TestApi api;
  late String token;

  setUp(() async {
    api = TestApi();
    token = await api.login();
  });

  Future<List<dynamic>> listExpenses([String query = '']) async {
    final response = await api.send('GET', '/despesas$query', token: token);
    expect(response.statusCode, 200);
    return decodeList(response);
  }

  List<String> idsOf(List<dynamic> items) => [
    for (final item in items) (item as JsonMap)['id'] as String,
  ];

  group('listagem e filtros', () {
    test('lista ordenada por data decrescente e id crescente', () async {
      final expenses = await listExpenses();
      expect(idsOf(expenses), [
        'exp_0001', // 2026-12-10
        'exp_0008', // 2026-11-29
        'exp_0007', // 2026-11-28
        'exp_0006', // 2026-11-25
        'exp_0005', // 2026-11-20
        'exp_0004', // 2026-10-06
        'exp_0003', // 2026-10-05
        'exp_0002', // 2026-09-20
      ]);
    });

    test('tripId filtra despesas de uma viagem', () async {
      final expenses = await listExpenses('?tripId=trip_0004');
      expect(expenses, hasLength(3));
    });

    test('tripId inexistente retorna lista vazia, não erro', () async {
      final response = await api.send(
        'GET',
        '/despesas?tripId=trip_9999',
        token: token,
      );
      expect(response.statusCode, 200);
      expect(await decodeList(response), isEmpty);
    });

    test('q busca descrição ou nome da viagem', () async {
      final byDescription = await listExpenses('?q=hotel');
      expect(idsOf(byDescription), ['exp_0003']);
      final byTripName = await listExpenses('?q=congresso');
      expect(
        idsOf(byTripName),
        containsAll(['exp_0002', 'exp_0003', 'exp_0004']),
      );
    });

    test('category e q combinam com AND', () async {
      final expenses = await listExpenses('?category=food&q=restaurantes');
      expect(idsOf(expenses), ['exp_0008']);
    });

    test('categoria desconhecida ou filtro extra retorna 422', () async {
      final badCategory = await api.send(
        'GET',
        '/despesas?category=luxo',
        token: token,
      );
      expect(badCategory.statusCode, 422);
      final extra = await api.send('GET', '/despesas?amount=10', token: token);
      expect(extra.statusCode, 422);
    });
  });

  group('detalhe', () {
    test('retorna tripName derivado do vínculo', () async {
      final response = await api.send(
        'GET',
        '/despesas/exp_0001',
        token: token,
      );
      expect(response.statusCode, 200);
      final json = await decode(response);
      expect(json['tripName'], 'Férias do Rio');
      expect(json['amount'], 1200);
    });

    test('id inexistente retorna 404', () async {
      final response = await api.send(
        'GET',
        '/despesas/exp_9999',
        token: token,
      );
      expect(response.statusCode, 404);
    });
  });

  group('criação', () {
    test('POST válido retorna 201 com id gerado e tripName', () async {
      final response = await api.send(
        'POST',
        '/despesas',
        body: expensePayload('trip_0001'),
        token: token,
      );
      expect(response.statusCode, 201);
      final json = await decode(response);
      expect(json['id'], 'exp_0009');
      expect(json['tripName'], 'Férias do Rio');
      expect(json['amount'], 80.5);
    });

    test(
      'despesa antes, durante ou depois da viagem é aceita (RN12)',
      () async {
        for (final date in ['2026-01-01', '2026-12-15', '2030-06-30']) {
          final response = await api.send(
            'POST',
            '/despesas',
            body: expensePayload('trip_0001', {'date': date}),
            token: token,
          );
          expect(response.statusCode, 201, reason: 'date=$date');
        }
      },
    );

    test('tripId de outra sessão ou inexistente retorna 422', () async {
      final response = await api.send(
        'POST',
        '/despesas',
        body: expensePayload('trip_9999'),
        token: token,
      );
      expect(response.statusCode, 422);
      expect((await errorFields(response))['tripId'], isNotNull);
    });

    test('valor inválido é rejeitado', () async {
      for (final amount in [0, -5, 1.001, 'dez']) {
        final response = await api.send(
          'POST',
          '/despesas',
          body: expensePayload('trip_0001', {'amount': amount}),
          token: token,
        );
        expect(response.statusCode, 422, reason: 'amount=$amount');
      }
    });

    test('categoria fora do conjunto de despesas é rejeitada', () async {
      final response = await api.send(
        'POST',
        '/despesas',
        body: expensePayload('trip_0001', {'category': 'other'}),
        token: token,
      );
      expect(response.statusCode, 422);
    });

    test('campo somente leitura tripName retorna 422', () async {
      final response = await api.send(
        'POST',
        '/despesas',
        body: expensePayload('trip_0001', {'tripName': 'Falso'}),
        token: token,
      );
      expect(response.statusCode, 422);
      expect((await errorFields(response))['tripName'], isNotNull);
    });

    test('campos obrigatórios ausentes retornam 422 por campo', () async {
      final response = await api.send(
        'POST',
        '/despesas',
        body: {'tripId': 'trip_0001'},
        token: token,
      );
      expect(response.statusCode, 422);
      final fields = await errorFields(response);
      expect(fields.keys, containsAll(['description', 'amount', 'date']));
    });
  });

  group('atualização', () {
    test('PUT substitui campos e preserva o id', () async {
      final response = await api.send(
        'PUT',
        '/despesas/exp_0001',
        body: expensePayload('trip_0001', {
          'amount': 1500,
          'notes': 'Ajustado',
        }),
        token: token,
      );
      expect(response.statusCode, 200);
      final json = await decode(response);
      expect(json['id'], 'exp_0001');
      expect(json['amount'], 1500);
      expect(json['notes'], 'Ajustado');
    });

    test('PUT pode mover a despesa para outra viagem da sessão', () async {
      final response = await api.send(
        'PUT',
        '/despesas/exp_0006',
        body: expensePayload('trip_0001', {'category': 'transport'}),
        token: token,
      );
      expect(response.statusCode, 200);
      expect((await decode(response))['tripName'], 'Férias do Rio');
    });

    test('PUT para viagem inexistente retorna 422', () async {
      final response = await api.send(
        'PUT',
        '/despesas/exp_0006',
        body: expensePayload('trip_9999'),
        token: token,
      );
      expect(response.statusCode, 422);
    });

    test('PUT de id inexistente retorna 404', () async {
      final response = await api.send(
        'PUT',
        '/despesas/exp_9999',
        body: expensePayload('trip_0001'),
        token: token,
      );
      expect(response.statusCode, 404);
    });
  });

  group('exclusão', () {
    test('DELETE remove só a despesa e atualiza o total da viagem', () async {
      final response = await api.send(
        'DELETE',
        '/despesas/exp_0007',
        token: token,
      );
      expect(response.statusCode, 204);

      final trip = await decode(
        await api.send('GET', '/viagens/trip_0004', token: token),
      );
      expect(trip['totalSpent'], 505);
      expect(trip['usedPercentage'], 50.5);
    });

    test('DELETE de id inexistente retorna 404', () async {
      final response = await api.send(
        'DELETE',
        '/despesas/exp_9999',
        token: token,
      );
      expect(response.statusCode, 404);
    });
  });
}
