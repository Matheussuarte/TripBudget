import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'api_error.dart';

/// Um objeto JSON já decodificado.
typedef JsonMap = Map<String, dynamic>;

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

/// Resposta JSON UTF-8 com o status informado.
Response jsonResponse(Object? body, {int status = 200}) {
  return Response(status, body: jsonEncode(body), headers: _jsonHeaders);
}

/// Resposta vazia (204 No Content).
Response noContent() => Response(204);

/// Lê o corpo da requisição como objeto JSON.
///
/// Lança [ApiError.badRequest] se o corpo estiver vazio, for JSON malformado
/// ou não for um objeto.
Future<JsonMap> readJsonObject(Request request) async {
  final raw = await request.readAsString();
  if (raw.trim().isEmpty) {
    throw const ApiError.badRequest('Request body is empty');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    throw const ApiError.badRequest();
  }
  if (decoded is! JsonMap) {
    throw const ApiError.badRequest('Request body must be a JSON object');
  }
  return decoded;
}
