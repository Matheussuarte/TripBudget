import 'package:shelf/shelf.dart';

import '../api_error.dart';
import '../latency.dart';
import '../request_path.dart';

const _textHeaders = {'content-type': 'text/plain; charset=utf-8'};

/// Simula falhas a pedido do cliente pelo cabeçalho `X-Fail`.
///
/// Vale para todas as rotas, exceto `/health`:
/// - `500`: responde `500 internal`.
/// - `expired`: responde `401 token_expired`.
/// - `timeout`: segura a requisição por [LatencyConfig.timeout] e responde
///   `504` com texto puro.
Middleware failureMiddleware(LatencyConfig config) {
  return (inner) {
    return (request) async {
      if (requestPath(request) == '/health') {
        return inner(request);
      }
      switch (request.headers['x-fail']?.trim().toLowerCase()) {
        case '500':
          throw const ApiError.internal('Simulated failure');
        case 'expired':
          throw const ApiError.tokenExpired();
        case 'timeout':
          await Future<void>.delayed(config.timeout);
          return Response(
            504,
            body: 'Simulated timeout',
            headers: _textHeaders,
          );
        default:
          return inner(request);
      }
    };
  };
}
