import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_error.dart';
import 'civil_date.dart';
import 'latency.dart';
import 'middleware/auth.dart';
import 'middleware/cors.dart';
import 'middleware/error_handler.dart';
import 'middleware/failure.dart';
import 'middleware/latency.dart';
import 'request_path.dart';
import 'routes/auth_routes.dart';
import 'routes/expense_routes.dart';
import 'routes/health_routes.dart';
import 'routes/me_routes.dart';
import 'routes/summary_routes.dart';
import 'routes/trip_routes.dart';
import 'seed.dart';
import 'store.dart';

/// Versão informada em `GET /health` (contrato §4).
const serverVersion = '1.0.0';

const _protectedPaths = [
  '/auth/logout',
  '/me',
  '/viagens',
  '/despesas',
  '/summary',
];

/// Monta o handler completo da API.
///
/// [store] pode ser passado para inspecionar sessões em testes; [clock]
/// fixa a data usada no cálculo de status em testes.
Handler createHandler({
  required Seed seed,
  LatencyConfig latency = const LatencyConfig(),
  SessionStore? store,
  Clock? clock,
}) {
  final sessions = store ?? SessionStore(seed);
  final now = clock ?? DateTime.now;

  Response notFound(Request request) =>
      ApiError.notFound('Route ${requestPath(request)} not found').toResponse();

  final protectedRouter = Router(notFoundHandler: notFound);
  final publicRouter = Router(notFoundHandler: notFound);

  registerHealthRoutes(publicRouter, version: serverVersion);
  registerAuthRoutes(
    publicRouter: publicRouter,
    protectedRouter: protectedRouter,
    store: sessions,
  );
  registerMeRoutes(protectedRouter);
  registerTripRoutes(protectedRouter, now);
  registerExpenseRoutes(protectedRouter);
  registerSummaryRoutes(protectedRouter);

  // Caminhos fora da lista protegida respondem 404 sem exigir token; os
  // protegidos passam por autenticação antes de chegar às rotas.
  final authorized = authMiddleware(sessions)(protectedRouter.call);
  publicRouter.mount('/', (Request request) {
    return _isProtected(requestPath(request))
        ? authorized(request)
        : notFound(request);
  });

  return const Pipeline()
      .addMiddleware(corsMiddleware())
      .addMiddleware(errorHandlerMiddleware())
      .addMiddleware(failureMiddleware(latency))
      .addMiddleware(latencyMiddleware(latency))
      .addHandler(publicRouter.call);
}

bool _isProtected(String path) {
  return _protectedPaths.any(
    (prefix) => path == prefix || path.startsWith('$prefix/'),
  );
}
