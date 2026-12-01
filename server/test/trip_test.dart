import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late TestApi api;
  late String token;

  setUp(() async {
    api = TestApi();
    token = await api.login();
  });

  Future<List<dynamic>> listTrips([String query = '']) async {
    final response = await api.send('GET', '/viagens$query', token: token);
    expect(response.statusCode, 200);
    return decodeList(response);
  }

  group('listagem e filtros', () {
    test('lista as viagens do seed ordenadas por startDate', () async {
      final trips = await listTrips();
      expect(trips.map((t) => (t as JsonMap)['id']).toList(), [
        'trip_0002', // 2026-10-05
        'trip_0004', // 2026-11-25
        'trip_0001', // 2026-12-10
        'trip_0003', // 2026-12-28
      ]);
    });

    test('status filtra pela data de hoje em Palmas', () async {
      final upcoming = await listTrips('?status=upcoming');
      expect(upcoming.map((t) => (t as JsonMap)['id']), [
        'trip_0001',
        'trip_0003',
      ]);
      final inProgress = await listTrips('?status=inProgress');
      expect(inProgress.map((t) => (t as JsonMap)['id']), ['trip_0004']);
      final completed = await listTrips('?status=completed');
      expect(completed.map((t) => (t as JsonMap)['id']), ['trip_0002']);
    });

    test('category filtra por código', () async {
      final trips = await listTrips('?category=leisure');
      expect(trips, hasLength(3));
      final business = await listTrips('?category=business');
      expect(business.map((t) => (t as JsonMap)['id']), ['trip_0002']);
    });

    test('categorias antigas family e other são rejeitadas', () async {
      for (final category in ['family', 'other']) {
        final response = await api.send(
          'POST',
          '/viagens',
          body: tripPayload({'category': category}),
          token: token,
        );
        expect(response.statusCode, 422, reason: 'category=$category');
      }
    });

    test('q busca nome ou destino sem diferenciar caixa', () async {
      final byDestination = await listTrips('?q=JANEIRO');
      expect(byDestination.map((t) => (t as JsonMap)['id']), ['trip_0001']);
      // "Aniversário" contém "rio" como substring, então também casa.
      final bySubstring = await listTrips('?q=RIO');
      expect(bySubstring.map((t) => (t as JsonMap)['id']), [
        'trip_0001',
        'trip_0003',
      ]);
      final byGramado = await listTrips('?q=gramado');
      expect(byGramado.map((t) => (t as JsonMap)['id']), ['trip_0003']);
    });

    test('filtros combinam com AND', () async {
      final trips = await listTrips('?category=leisure&status=inProgress');
      expect(trips.map((t) => (t as JsonMap)['id']), ['trip_0004']);
    });

    test('q vazio equivale à ausência do filtro', () async {
      expect(await listTrips('?q=%20%20'), hasLength(4));
    });

    test('filtro sem resultados retorna lista vazia', () async {
      expect(await listTrips('?q=nada-combina'), isEmpty);
    });

    test('filtro desconhecido ou valor inválido retorna 422', () async {
      final unknown = await api.send(
        'GET',
        '/viagens?cidade=Rio',
        token: token,
      );
      expect(unknown.statusCode, 422);
      final invalidStatus = await api.send(
        'GET',
        '/viagens?status=pendente',
        token: token,
      );
      expect(invalidStatus.statusCode, 422);
      final invalidCategory = await api.send(
        'GET',
        '/viagens?category=luxo',
        token: token,
      );
      expect(invalidCategory.statusCode, 422);
    });
  });

  group('detalhe', () {
    test('retorna campos derivados do seed', () async {
      final response = await api.send(
        'GET',
        '/viagens/trip_0002',
        token: token,
      );
      expect(response.statusCode, 200);
      final json = await decode(response);
      expect(json['status'], 'completed');
      expect(json['budget'], 3200);
      expect(json['totalSpent'], 2210);
      expect(json['available'], 990);
      expect(json['usedPercentage'], 69.06);
    });

    test('id inexistente retorna 404 not_found', () async {
      final response = await api.send(
        'GET',
        '/viagens/trip_9999',
        token: token,
      );
      expect(response.statusCode, 404);
      expect(await errorCode(response), 'not_found');
    });
  });

  group('criação', () {
    test('POST com payload válido retorna 201 e id gerado', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: tripPayload(),
        token: token,
      );
      expect(response.statusCode, 201);
      final json = await decode(response);
      expect(json['id'], 'trip_0005');
      expect(json['status'], 'upcoming');
      expect(json['totalSpent'], 0);
      expect(json['available'], 1000);
      expect(json['usedPercentage'], 0);
      expect(json['startDate'], '2027-02-01');
    });

    test('ids nunca são reutilizados após exclusão', () async {
      final first = await decode(
        await api.send('POST', '/viagens', body: tripPayload(), token: token),
      );
      expect(first['id'], 'trip_0005');
      await api.send('DELETE', '/viagens/trip_0005', token: token);

      final second = await decode(
        await api.send('POST', '/viagens', body: tripPayload(), token: token),
      );
      expect(second['id'], 'trip_0006');
    });

    test('campos obrigatórios ausentes retornam 422 por campo', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: {'name': '   '},
        token: token,
      );
      expect(response.statusCode, 422);
      final fields = await errorFields(response);
      expect(
        fields.keys,
        containsAll(['name', 'destination', 'startDate', 'endDate', 'budget']),
      );
    });

    test('orçamento zero, negativo ou com três casas é rejeitado', () async {
      for (final budget in [0, -10, 10.001, 'abc']) {
        final response = await api.send(
          'POST',
          '/viagens',
          body: tripPayload({'budget': budget}),
          token: token,
        );
        expect(response.statusCode, 422, reason: 'budget=$budget');
        expect((await errorFields(response)).containsKey('budget'), isTrue);
      }
    });

    test('orçamento com duas casas é aceito', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: tripPayload({'budget': 1234.56}),
        token: token,
      );
      expect(response.statusCode, 201);
      expect((await decode(response))['budget'], 1234.56);
    });

    test('datas inválidas ou inexistentes são rejeitadas', () async {
      for (final date in ['2026-02-30', '10/12/2026', '2026-12-1']) {
        final response = await api.send(
          'POST',
          '/viagens',
          body: tripPayload({'startDate': date}),
          token: token,
        );
        expect(response.statusCode, 422, reason: 'startDate=$date');
      }
    });

    test('endDate anterior a startDate é rejeitado', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: tripPayload({'startDate': '2027-02-10', 'endDate': '2027-02-01'}),
        token: token,
      );
      expect(response.statusCode, 422);
      expect((await errorFields(response))['endDate'], isNotNull);
    });

    test('categoria desconhecida é rejeitada', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: tripPayload({'category': 'luxo'}),
        token: token,
      );
      expect(response.statusCode, 422);
    });

    test('campos somente leitura no payload retornam 422', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: tripPayload({'status': 'completed', 'totalSpent': 0}),
        token: token,
      );
      expect(response.statusCode, 422);
      final fields = await errorFields(response);
      expect(fields.keys, containsAll(['status', 'totalSpent']));
    });

    test('description vazia vira null', () async {
      final response = await api.send(
        'POST',
        '/viagens',
        body: tripPayload({'description': '   '}),
        token: token,
      );
      expect((await decode(response))['description'], isNull);
    });
  });

  group('atualização', () {
    test('PUT substitui campos editáveis e preserva o id', () async {
      final response = await api.send(
        'PUT',
        '/viagens/trip_0001',
        body: tripPayload({'name': 'Novo nome', 'budget': 6000}),
        token: token,
      );
      expect(response.statusCode, 200);
      final json = await decode(response);
      expect(json['id'], 'trip_0001');
      expect(json['name'], 'Novo nome');
      expect(json['budget'], 6000);
      expect(json['totalSpent'], 1200);
    });

    test('PUT de id inexistente retorna 404', () async {
      final response = await api.send(
        'PUT',
        '/viagens/trip_9999',
        body: tripPayload(),
        token: token,
      );
      expect(response.statusCode, 404);
    });

    test('PUT sem campo opcional anula a descrição', () async {
      await api.send(
        'PUT',
        '/viagens/trip_0002',
        body: {
          'name': 'Congresso',
          'destination': 'São Paulo, SP',
          'startDate': '2026-10-05',
          'endDate': '2026-10-08',
          'budget': 3200,
          'category': 'business',
        },
        token: token,
      );
      final json = await decode(
        await api.send('GET', '/viagens/trip_0002', token: token),
      );
      expect(json['description'], isNull);
    });
  });

  group('exclusão em cascata', () {
    test('DELETE remove a viagem e suas despesas em uma operação', () async {
      final response = await api.send(
        'DELETE',
        '/viagens/trip_0002',
        token: token,
      );
      expect(response.statusCode, 204);

      final expenses = await decodeList(
        await api.send('GET', '/despesas', token: token),
      );
      expect(
        expenses.where((e) => (e as JsonMap)['tripId'] == 'trip_0002'),
        isEmpty,
      );
      final trips = await decodeList(
        await api.send('GET', '/viagens', token: token),
      );
      expect(trips, hasLength(3));
    });

    test('DELETE de id inexistente retorna 404', () async {
      final response = await api.send(
        'DELETE',
        '/viagens/trip_9999',
        token: token,
      );
      expect(response.statusCode, 404);
    });
  });

  group('isolamento', () {
    test('alterações não afetam o seed nem outra sessão', () async {
      await api.send('DELETE', '/viagens/trip_0001', token: token);
      expect(api.seed.findByEmail('ana@tripbudget.dev')!.trips, hasLength(4));

      final otherToken = await api.login();
      final trips = await decodeList(
        await api.send('GET', '/viagens', token: otherToken),
      );
      expect(trips, hasLength(4));
    });
  });
}
