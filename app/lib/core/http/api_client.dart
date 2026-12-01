import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../failure.dart';
import '../result.dart';

/// Cliente HTTP centralizado. Não conhece telas nem regras de negócio.
///
/// O token e o aviso de sessão expirada chegam por callbacks, para que o cliente
/// não dependa de Provider nem de navegação.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.httpClient,
    required this.tokenOf,
    required this.onSessionExpired,
    this.timeout = const Duration(seconds: 15),
  });

  final Uri baseUrl;
  final http.Client httpClient;
  final String? Function() tokenOf;
  final void Function() onSessionExpired;

  /// Tempo máximo por requisição (contrato §5).
  final Duration timeout;

  /// Envia uma requisição JSON e devolve o corpo decodificado, ou `null` em 204.
  ///
  /// Rotas protegidas exigem token; sem token, falham antes de sair do aplicativo.
  /// Um 401 em rota protegida avisa a sessão uma única vez via [onSessionExpired].
  Future<Result<Object?>> send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool requiresAuth = true,
  }) async {
    final token = tokenOf();
    if (requiresAuth && token == null) {
      return Failure<Object?>(const AppFailure(FailureKind.unauthorized));
    }

    final uri = baseUrl.replace(
      path: path,
      queryParameters: query == null || query.isEmpty ? null : query,
    );
    final request = http.Request(method, uri)
      ..headers['accept'] = 'application/json';
    if (body != null) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    if (requiresAuth) {
      request.headers['authorization'] = 'Bearer $token';
    }

    try {
      // Um único timeout cobre envio e leitura do corpo (contrato §5).
      final response = await _perform(request).timeout(timeout);
      return _interpret(response, requiresAuth: requiresAuth);
    } on TimeoutException {
      return Failure<Object?>(const AppFailure(FailureKind.timeout));
    } on http.ClientException {
      return Failure<Object?>(const AppFailure(FailureKind.network));
    }
  }

  Future<http.Response> _perform(http.Request request) async {
    final streamed = await httpClient.send(request);
    return http.Response.fromStream(streamed);
  }

  Result<Object?> _interpret(
    http.Response response, {
    required bool requiresAuth,
  }) {
    final status = response.statusCode;
    if (status == 204) {
      return Success<Object?>(null);
    }
    // A falha simulada de timeout do servidor responde 504 em texto puro.
    if (status == 504) {
      return Failure<Object?>(const AppFailure(FailureKind.timeout));
    }

    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (status >= 200 && status < 300) {
      if (text.trim().isEmpty) {
        return Failure<Object?>(
          const AppFailure(FailureKind.unexpectedResponse),
        );
      }
      try {
        return Success<Object?>(jsonDecode(text));
      } on FormatException {
        return Failure<Object?>(
          const AppFailure(FailureKind.unexpectedResponse),
        );
      }
    }

    final error = _readError(text);
    if (requiresAuth && status == 401) {
      onSessionExpired();
    }
    return Failure<Object?>(_failureFor(status, error));
  }

  AppFailure _failureFor(int status, _ApiError error) {
    return switch (error.code) {
      'invalid_credentials' => const AppFailure(FailureKind.invalidCredentials),
      'unauthorized' ||
      'token_expired' => const AppFailure(FailureKind.unauthorized),
      'validation' => AppFailure(FailureKind.validation, fields: error.fields),
      'not_found' => const AppFailure(FailureKind.notFound),
      'bad_request' => const AppFailure(FailureKind.badRequest),
      'internal' => const AppFailure(FailureKind.server),
      _ when status >= 500 => const AppFailure(FailureKind.server),
      _ => const AppFailure(FailureKind.unexpectedResponse),
    };
  }

  _ApiError _readError(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic> && decoded['error'] is Map) {
        final error = decoded['error'] as Map;
        final rawFields = error['fields'];
        final fields = rawFields is Map
            ? {
                for (final entry in rawFields.entries)
                  entry.key.toString(): entry.value.toString(),
              }
            : <String, String>{};
        final code = error['code'];
        return _ApiError(code is String ? code : null, fields);
      }
    } on FormatException {
      // Corpo que não é JSON: tratado pelo status HTTP.
    }
    return const _ApiError(null, {});
  }
}

class _ApiError {
  const _ApiError(this.code, this.fields);

  final String? code;
  final Map<String, String> fields;
}
