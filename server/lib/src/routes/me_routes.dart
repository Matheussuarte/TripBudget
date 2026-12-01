import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../json.dart';
import '../middleware/auth.dart';

/// `GET /me`: perfil do usuário da sessão, sem senha.
void registerMeRoutes(Router router) {
  router.get('/me', (Request request) {
    return jsonResponse(request.session.user.toJson());
  });
}
