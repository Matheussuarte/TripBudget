import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:tripbudget_server/tripbudget_server.dart';

typedef JsonMap = Map<String, dynamic>;

/// Relógio fixo: 30/11/2026 15:00 UTC, que é 30/11/2026 12:00 em Palmas.
DateTime fixedNow() => DateTime.utc(2026, 11, 30, 15);

/// Seed real do projeto, lido a partir da pasta `server/`.
Seed loadSeed() => Seed.fromFile(File('seed.json'));

/// Cliente que fala com o handler em processo, sem sockets.
class TestApi {
  TestApi({
    Seed? seed,
    LatencyConfig latency = LatencyConfig.none,
    Clock? clock,
  }) : seed = seed ?? loadSeed() {
    store = SessionStore(this.seed);
    handler = createHandler(
      seed: this.seed,
      latency: latency,
      store: store,
      clock: clock ?? fixedNow,
    );
  }

  final Seed seed;
  late final SessionStore store;
  late final Handler handler;

  Future<Response> send(
    String method,
    String path, {
    Object? body,
    String? token,
    Map<String, String> headers = const {},
  }) {
    final request = Request(
      method,
      Uri.parse('http://localhost$path'),
      body: body == null ? null : (body is String ? body : jsonEncode(body)),
      headers: {
        if (body != null) 'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
        ...headers,
      },
    );
    return Future.value(handler(request));
  }

  /// Faz login e devolve o token; falha o teste se o login não funcionar.
  Future<String> login({
    String email = 'ana@tripbudget.dev',
    String password = '123456',
  }) async {
    final response = await send(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    if (response.statusCode != 200) {
      throw StateError('login failed: ${response.statusCode}');
    }
    return (await decode(response))['token'] as String;
  }
}

Future<JsonMap> decode(Response response) async {
  return jsonDecode(await response.readAsString()) as JsonMap;
}

Future<List<dynamic>> decodeList(Response response) async {
  return jsonDecode(await response.readAsString()) as List<dynamic>;
}

Future<String> errorCode(Response response) async {
  final json = await decode(response);
  return (json['error'] as JsonMap)['code'] as String;
}

Future<JsonMap> errorFields(Response response) async {
  final json = await decode(response);
  return (json['error'] as JsonMap)['fields'] as JsonMap;
}

/// Payload válido de viagem, com sobrescritas opcionais.
JsonMap tripPayload([JsonMap overrides = const {}]) => {
  'name': 'Férias de teste',
  'destination': 'Palmas, TO',
  'startDate': '2027-02-01',
  'endDate': '2027-02-05',
  'budget': 1000,
  'category': 'leisure',
  'description': null,
  ...overrides,
};

/// Payload válido de despesa, com sobrescritas opcionais.
JsonMap expensePayload(String tripId, [JsonMap overrides = const {}]) => {
  'tripId': tripId,
  'description': 'Jantar',
  'amount': 80.5,
  'category': 'food',
  'date': '2026-11-30',
  'notes': null,
  ...overrides,
};
