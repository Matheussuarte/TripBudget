import 'package:test/test.dart';
import 'package:tripbudget_server/tripbudget_server.dart';

import 'helpers.dart';

void main() {
  late TestApi api;

  setUp(() => api = TestApi());

  test('X-Fail: 500 responde 500 internal', () async {
    final response = await api.send(
      'GET',
      '/health',
      headers: {'x-fail': '500'},
    );
    // /health é isento de falhas simuladas.
    expect(response.statusCode, 200);

    final token = await api.login();
    final failed = await api.send(
      'GET',
      '/viagens',
      token: token,
      headers: {'x-fail': '500'},
    );
    expect(failed.statusCode, 500);
    expect(await errorCode(failed), 'internal');
  });

  test(
    'X-Fail: expired responde 401 token_expired, inclusive no login',
    () async {
      final token = await api.login();
      final protected = await api.send(
        'GET',
        '/me',
        token: token,
        headers: {'x-fail': 'expired'},
      );
      expect(protected.statusCode, 401);
      expect(await errorCode(protected), 'token_expired');

      final login = await api.send(
        'POST',
        '/auth/login',
        body: {'email': 'ana@tripbudget.dev', 'password': '123456'},
        headers: {'x-fail': 'expired'},
      );
      expect(await errorCode(login), 'token_expired');
    },
  );

  test('X-Fail: timeout responde 504 em texto puro após o atraso', () async {
    final slow = TestApi(
      latency: const LatencyConfig(
        minMs: 0,
        maxMs: 0,
        timeout: Duration(milliseconds: 20),
      ),
    );
    final response = await slow.send(
      'GET',
      '/summary',
      token: await slow.login(),
      headers: {'x-fail': 'timeout'},
    );
    expect(response.statusCode, 504);
    expect(response.headers['content-type'], startsWith('text/plain'));
    expect(await response.readAsString(), 'Simulated timeout');
  });

  test('X-Fail com valor desconhecido é ignorado', () async {
    final response = await api.send(
      'GET',
      '/health',
      headers: {'x-fail': 'qualquer-coisa'},
    );
    expect(response.statusCode, 200);
  });

  test('X-Delay-Ms atrasa a resposta pelo valor exato informado', () async {
    final stopwatch = Stopwatch()..start();
    final response = await api.send(
      'GET',
      '/health',
      headers: {'x-delay-ms': '120'},
    );
    stopwatch.stop();
    expect(response.statusCode, 200);
    expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(110));
  });
}
