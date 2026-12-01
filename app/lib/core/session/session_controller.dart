import 'package:flutter/foundation.dart';

import '../../data/models/auth_session.dart';
import '../../data/models/user_profile.dart';

/// Motivo pelo qual a sessão terminou, para a tela de Login explicar o que aconteceu.
enum SessionEndReason { loggedOut, expired }

/// Sessão compartilhada em memória. Não persiste token entre execuções,
/// já que o MockServer também não mantém sessões após reiniciar.
class SessionController extends ChangeNotifier {
  String? _token;
  UserProfile? _user;
  SessionEndReason? _lastEndReason;

  String? get token => _token;
  UserProfile? get user => _user;
  bool get isSignedIn => _token != null;
  SessionEndReason? get lastEndReason => _lastEndReason;

  void start(AuthSession session) {
    _token = session.token;
    _user = session.user;
    _lastEndReason = null;
    notifyListeners();
  }

  /// Descarta a sessão. Chamadas repetidas não notificam de novo, o que
  /// evita redirecionamentos duplicados quando várias requisições falham.
  void end(SessionEndReason reason) {
    if (_token == null) {
      return;
    }
    _token = null;
    _user = null;
    _lastEndReason = reason;
    notifyListeners();
  }
}
