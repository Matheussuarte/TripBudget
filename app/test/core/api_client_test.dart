import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/http/api_client.dart';
import 'package:tripbudget_app/core/result.dart';

final _base = Uri.parse('http://localhost:8080');

/// Cliente com envio e leitura do corpo lentos, para testar o timeout total.
class _SlowClient extends http.BaseClient {
  _SlowClient(this.sendDelay, this.bodyDelay);

  final Duration sendDelay;
  final Duration bodyDelay;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await Future<void>.delayed(sendDelay);
    Stream<List<int>> body() async* {
      await Future<void>.delayed(bodyDelay);
      yield utf8.encode('{}');
    }

    return http.StreamedResponse(body(), 200);
  }
}

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  late int expiredCalls;
  late http.Request? captured;

  ApiClient buildClient(
    Future<http.Response> Function(http.Request) handler, {
    String? token = 'tok_123',
    Duration timeout = const Duration(seconds: 15),
  }) {
    return ApiClient(
      baseUrl: _base,
      httpClient: MockClient(handler),
      tokenOf: () => token,
      onSessionExpired: () => expiredCalls++,
      timeout: timeout,
    );
  }

  setUp(() {
    expiredCalls = 0;
    captured = null;
  });

  test(
    'envia Bearer em rota protegida e devolve o JSON decodificado',
    () async {
      final api = buildClient((request) async {
        captured = request;
        return _json({'id': 'user_0001'}, 200);
      });

      final result = await api.send('GET', '/me');

      expect(result, isA<Success<Object?>>());
      expect((result as Success<Object?>).value, {'id': 'user_0001'});
      expect(captured!.url.path, '/me');
      expect(captured!.headers['authorization'], 'Bearer tok_123');
      expect(captured!.headers['accept'], 'application/json');
    },
  );

  test('rota pública não envia Authorization', () async {
    final api = buildClient((request) async {
      captured = request;
      return _json({'status': 'ok'}, 200);
    });

    await api.send('GET', '/health', requiresAuth: false);

    expect(captured!.headers.containsKey('authorization'), isFalse);
  });

  test('sem token em rota protegida falha sem chamar a rede', () async {
    var calls = 0;
    final api = buildClient((request) async {
      calls++;
      return _json({}, 200);
    }, token: null);

    final result = await api.send('GET', '/viagens');

    expect(_failureOf(result).kind, FailureKind.unauthorized);
    expect(calls, 0);
  });

  test('POST serializa o corpo como JSON UTF-8', () async {
    final api = buildClient((request) async {
      captured = request;
      return _json({'id': 'trip_0005'}, 201);
    });

    await api.send('POST', '/viagens', body: {'name': 'Férias'});

    expect(captured!.headers['content-type'], startsWith('application/json'));
    expect(jsonDecode(captured!.body), {'name': 'Férias'});
  });

  test('query é codificada na URL', () async {
    final api = buildClient((request) async {
      captured = request;
      return _json([], 200);
    });

    await api.send(
      'GET',
      '/viagens',
      query: {'status': 'upcoming', 'q': 'Rio de'},
    );

    expect(captured!.url.queryParameters, {
      'status': 'upcoming',
      'q': 'Rio de',
    });
  });

  test('204 devolve sucesso sem corpo', () async {
    final api = buildClient((request) async => http.Response('', 204));

    final result = await api.send('DELETE', '/viagens/trip_0001');

    expect(result, isA<Success<Object?>>());
    expect((result as Success<Object?>).value, isNull);
  });

  test(
    '401 de login não encerra a sessão e vira credenciais inválidas',
    () async {
      final api = buildClient(
        (request) async => _json({
          'error': {'code': 'invalid_credentials', 'message': 'x'},
        }, 401),
        token: null,
      );

      final result = await api.send('POST', '/auth/login', requiresAuth: false);

      expect(_failureOf(result).kind, FailureKind.invalidCredentials);
      expect(expiredCalls, 0);
    },
  );

  test('401 em rota protegida avisa a sessão expirada uma vez', () async {
    final api = buildClient(
      (request) async => _json({
        'error': {'code': 'unauthorized', 'message': 'x'},
      }, 401),
    );

    final result = await api.send('GET', '/me');

    expect(_failureOf(result).kind, FailureKind.unauthorized);
    expect(expiredCalls, 1);
  });

  test('token_expired também encerra a sessão', () async {
    final api = buildClient(
      (request) async => _json({
        'error': {'code': 'token_expired', 'message': 'x'},
      }, 401),
    );

    await api.send('GET', '/summary');

    expect(expiredCalls, 1);
  });

  test('422 expõe erros por campo', () async {
    final api = buildClient(
      (request) async => _json({
        'error': {
          'code': 'validation',
          'message': 'Invalid trip',
          'fields': {'budget': 'must be greater than zero'},
        },
      }, 422),
    );

    final failure = _failureOf(await api.send('POST', '/viagens', body: {}));

    expect(failure.kind, FailureKind.validation);
    expect(failure.fields, {'budget': 'must be greater than zero'});
  });

  test('404, 400 e 500 viram falhas tratadas', () async {
    final notFound = buildClient(
      (request) async => _json({
        'error': {'code': 'not_found', 'message': 'x'},
      }, 404),
    );
    expect(
      _failureOf(await notFound.send('GET', '/viagens/x')).kind,
      FailureKind.notFound,
    );

    final badRequest = buildClient(
      (request) async => _json({
        'error': {'code': 'bad_request', 'message': 'x'},
      }, 400),
    );
    expect(
      _failureOf(await badRequest.send('POST', '/viagens')).kind,
      FailureKind.badRequest,
    );

    final internal = buildClient(
      (request) async => _json({
        'error': {'code': 'internal', 'message': 'x'},
      }, 500),
    );
    expect(
      _failureOf(await internal.send('GET', '/viagens')).kind,
      FailureKind.server,
    );
  });

  test('504 em texto puro vira timeout', () async {
    final api = buildClient(
      (request) async => http.Response(
        'Simulated timeout',
        504,
        headers: {'content-type': 'text/plain'},
      ),
    );

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.timeout,
    );
  });

  test('erro de conexão vira falha de rede', () async {
    final api = buildClient(
      (request) async => throw http.ClientException('connection refused'),
    );

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.network,
    );
  });

  test('resposta lenta vira timeout do cliente', () async {
    final api = buildClient((request) async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return _json({}, 200);
    }, timeout: const Duration(milliseconds: 20));

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.timeout,
    );
  });

  test('timeout cobre envio e leitura do corpo em conjunto', () async {
    // Cada etapa fica abaixo do limite, mas o total passa dele.
    final api = ApiClient(
      baseUrl: _base,
      httpClient: _SlowClient(
        const Duration(milliseconds: 70),
        const Duration(milliseconds: 70),
      ),
      tokenOf: () => 'tok',
      onSessionExpired: () {},
      timeout: const Duration(milliseconds: 100),
    );

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.timeout,
    );
  });

  test('código de erro não textual vira falha tratada, sem exceção', () async {
    final api = buildClient(
      (request) async =>
          _json({'error': {'code': 123, 'message': 'x'}}, 422),
    );

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.unexpectedResponse,
    );
  });

  test('JSON malformado em resposta 200 vira resposta inesperada', () async {
    final api = buildClient((request) async => http.Response('{oops', 200));

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.unexpectedResponse,
    );
  });

  test('erro 5xx sem envelope ainda é falha de servidor', () async {
    final api = buildClient((request) async => http.Response('boom', 502));

    expect(
      _failureOf(await api.send('GET', '/viagens')).kind,
      FailureKind.server,
    );
  });
}

AppFailure _failureOf(Result<Object?> result) {
  expect(result, isA<Failure<Object?>>());
  return (result as Failure<Object?>).failure;
}
