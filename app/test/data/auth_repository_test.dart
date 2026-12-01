import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/http/api_client.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/data/repositories/auth_repository.dart';

HttpAuthRepository _repository(
  Future<http.Response> Function(http.Request) handler, {
  void Function()? onExpired,
}) {
  final api = ApiClient(
    baseUrl: Uri.parse('http://localhost:8080'),
    httpClient: MockClient(handler),
    tokenOf: () => 'tok_teste',
    onSessionExpired: onExpired ?? () {},
  );
  return HttpAuthRepository(api);
}

void main() {
  test('login válido devolve AuthSession e envia e-mail e senha', () async {
    http.Request? captured;
    final repository = _repository((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'token': 'tok_exemplo',
          'user': {
            'id': 'user_0001',
            'name': 'Ana',
            'email': 'ana@tripbudget.dev',
          },
        }),
        200,
      );
    });

    final result = await repository.login(
      email: 'ana@tripbudget.dev',
      password: '123456',
    );

    expect(captured!.url.path, '/auth/login');
    expect(jsonDecode(captured!.body), {
      'email': 'ana@tripbudget.dev',
      'password': '123456',
    });
    expect(result, isA<Success>());
    expect((result as Success).value.user.name, 'Ana');
  });

  test(
    'senha incorreta vira falha de credenciais sem encerrar sessão',
    () async {
      var expired = 0;
      final repository = _repository(
        (request) async => http.Response(
          jsonEncode({
            'error': {'code': 'invalid_credentials', 'message': 'x'},
          }),
          401,
        ),
        onExpired: () => expired++,
      );

      final result = await repository.login(email: 'a@b.c', password: 'errada');

      expect(result, isA<Failure>());
      expect((result as Failure).failure.kind, FailureKind.invalidCredentials);
      expect(expired, 0);
    },
  );

  test('logout com 204 é sucesso', () async {
    final repository = _repository((request) async => http.Response('', 204));

    final result = await repository.logout();

    expect(result, isA<Success<void>>());
  });

  test('falha de rede no logout é devolvida para o chamador decidir', () async {
    final repository = _repository(
      (request) async => throw http.ClientException('offline'),
    );

    final result = await repository.logout();

    expect((result as Failure).failure.kind, FailureKind.network);
  });

  test('resposta de login sem token vira resposta inesperada', () async {
    final repository = _repository(
      (request) async => http.Response(jsonEncode({'user': {}}), 200),
    );

    final result = await repository.login(email: 'a@b.c', password: 'x');

    expect((result as Failure).failure.kind, FailureKind.unexpectedResponse);
  });
}
