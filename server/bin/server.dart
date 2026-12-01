import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:tripbudget_server/tripbudget_server.dart';

/// Inicializa o servidor. Sem regras de negócio: apenas lê configuração.
///
/// Variáveis: `PORT` (padrão 8080), `SEED_FILE` (padrão `seed.json`),
/// `LATENCY_MIN_MS` e `LATENCY_MAX_MS`.
Future<void> main() async {
  final env = Platform.environment;
  final port = int.tryParse(env['PORT'] ?? '') ?? 8080;
  final seedFile = File(env['SEED_FILE'] ?? 'seed.json');
  if (!seedFile.existsSync()) {
    stderr.writeln('seed.json not found at ${seedFile.path}');
    exitCode = 1;
    return;
  }

  final seed = Seed.fromFile(seedFile);
  final latency = LatencyConfig.fromEnvironment(env);
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(createHandler(seed: seed, latency: latency));

  final server = await serve(handler, InternetAddress.anyIPv4, port);
  stdout
    ..writeln('TripBudget API v$serverVersion')
    ..writeln('Listening on http://localhost:${server.port}')
    ..writeln('Seed: ${seedFile.path} (${seed.users.length} users)')
    ..writeln('Latency: ${latency.minMs}-${latency.maxMs} ms');
}
