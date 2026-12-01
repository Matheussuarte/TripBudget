import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late TestApi api;

  setUp(() => api = TestApi());

  group('login', () {
    test('credenciais válidas devolvem token e usuário sem senha', () async {
      final response = await api.send(
        'POST',
        '/auth/login',
        body: {'email': 'ana@tripbudget.dev', 'password': '123456'},
      );
      expect(response.statusCode, 200);
      final json = await decode(response);
      expect(json['token'], startsWith('tok_'));
      expect(json['user'], {
        'id': 'user_0001',
        'name': 'Ana',
        'email': 'ana@tripbudget.dev',
      });
      expect(json.toString(), isNot(contains('123456')));
    });

    test('senha incorreta retorna 401 invalid_credentials', () async {
      final response = await api.send(
        'POST',
        '/auth/login',
        body: {'email': 'ana@tripbudget.dev', 'password': 'errada'},
      );
      expect(response.statusCode, 401);
      expect(await errorCode(response), 'invalid_credentials');
    });

    test('e-mail desconhecido retorna 401 invalid_credentials', () async {
      final response = await api.send(
        'POST',
        '/auth/login',
        body: {'email': 'ninguem@tripbudget.dev', 'password': '123456'},
      );
      expect(response.statusCode, 401);
      expect(await errorCode(response), 'invalid_credentials');
    });

    test(
      'campos ausentes ou vazios retornam 422 com erros por campo',
      () async {
        final response = await api.send(
          'POST',
          '/auth/login',
          body: {'email': '  ', 'password': ''},
        );
        expect(response.statusCode, 422);
        final fields = await errorFields(response);
        expect(fields.keys, containsAll(['email', 'password']));
      },
    );

    test('corpo malformado retorna 400 bad_request', () async {
      final response = await api.send('POST', '/auth/login', body: '{oops');
      expect(response.statusCode, 400);
      expect(await errorCode(response), 'bad_request');
    });

    test('corpo que não é objeto retorna 400 bad_request', () async {
      final response = await api.send('POST', '/auth/login', body: '[1, 2]');
      expect(response.statusCode, 400);
    });

    test('corpo vazio retorna 422 com campos ausentes', () async {
      final response = await api.send('POST', '/auth/login', body: '');
      expect(response.statusCode, 422);
      final fields = await errorFields(response);
      expect(fields.keys, containsAll(['email', 'password']));
    });

    test('esquema Bearer é aceito em qualquer caixa', () async {
      final token = await api.login();
      final response = await api.send(
        'GET',
        '/me',
        headers: {'authorization': 'bearer $token'},
      );
      expect(response.statusCode, 200);
    });

    test('dois logins do mesmo usuário geram sessões independentes', () async {
      final first = await api.login();
      final second = await api.login();
      expect(first, isNot(second));

      final created = await api.send(
        'POST',
        '/viagens',
        body: tripPayload(),
        token: first,
      );
      expect(created.statusCode, 201);

      final secondTrips = await decodeList(
        await api.send('GET', '/viagens', token: second),
      );
      expect(
        secondTrips,
        hasLength(4),
        reason: 'a segunda sessão não enxerga a viagem criada na primeira',
      );
    });
  });

  group('autenticação das rotas protegidas', () {
    test('sem header Authorization retorna 401 unauthorized', () async {
      final response = await api.send('GET', '/me');
      expect(response.statusCode, 401);
      expect(await errorCode(response), 'unauthorized');
    });

    test('token desconhecido retorna 401 unauthorized', () async {
      final response = await api.send('GET', '/me', token: 'tok_invalido');
      expect(response.statusCode, 401);
      expect(await errorCode(response), 'unauthorized');
    });

    test('esquema diferente de Bearer retorna 401', () async {
      final response = await api.send(
        'GET',
        '/me',
        headers: {'authorization': 'Basic abc'},
      );
      expect(response.statusCode, 401);
    });

    test('GET /me devolve o usuário da sessão', () async {
      final token = await api.login();
      final response = await api.send('GET', '/me', token: token);
      expect(response.statusCode, 200);
      expect((await decode(response))['email'], 'ana@tripbudget.dev');
    });
  });

  group('logout', () {
    test('retorna 204 sem corpo e invalida o token', () async {
      final token = await api.login();
      final logout = await api.send('POST', '/auth/logout', token: token);
      expect(logout.statusCode, 204);
      expect(await logout.readAsString(), isEmpty);

      final after = await api.send('GET', '/me', token: token);
      expect(after.statusCode, 401);
      expect(api.store.activeSessions, 0);
    });

    test('logout sem token retorna 401', () async {
      final response = await api.send('POST', '/auth/logout');
      expect(response.statusCode, 401);
    });

    test('login depois do logout restaura o seed', () async {
      final token = await api.login();
      await api.send('POST', '/viagens', body: tripPayload(), token: token);
      await api.send('POST', '/auth/logout', token: token);

      final newToken = await api.login();
      final trips = await decodeList(
        await api.send('GET', '/viagens', token: newToken),
      );
      expect(trips, hasLength(4));
    });
  });

  group('rotas', () {
    test('health é público e informa versão', () async {
      final response = await api.send('GET', '/health');
      expect(response.statusCode, 200);
      expect(await decode(response), {'status': 'ok', 'version': '1.0.0'});
    });

    test('rota inexistente sem token retorna 404, não 401', () async {
      final response = await api.send('GET', '/inexistente');
      expect(response.statusCode, 404);
      expect(await errorCode(response), 'not_found');
    });

    test('rota inexistente com token também retorna 404', () async {
      final token = await api.login();
      final response = await api.send('GET', '/inexistente', token: token);
      expect(response.statusCode, 404);
    });

    test('OPTIONS responde 204 com cabeçalhos CORS', () async {
      final response = await api.send('OPTIONS', '/viagens');
      expect(response.statusCode, 204);
      expect(response.headers['access-control-allow-origin'], '*');
    });

    test('erros também recebem cabeçalhos CORS', () async {
      final response = await api.send('GET', '/me');
      expect(response.headers['access-control-allow-origin'], '*');
    });
  });
}
