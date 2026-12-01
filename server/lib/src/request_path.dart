import 'package:shelf/shelf.dart';

/// Caminho da requisição com barra inicial, por exemplo `/viagens/trip_0001`.
String requestPath(Request request) {
  final path = request.url.path;
  return path.startsWith('/') ? path : '/$path';
}
