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
/// Corpo vazio é tratado como objeto sem campos, para que a validação de
/// cada rota responda 422 com `fields` (campos ausentes). Lança
/// [ApiError.badRequest] apenas se o JSON for malformado ou não for objeto.
Future<JsonMap> readJsonObject(Request request) async {
  final raw = await request.readAsString();
  if (raw.trim().isEmpty) {
    return <String, dynamic>{};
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
