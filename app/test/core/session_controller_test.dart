import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/session/session_controller.dart';
import 'package:tripbudget_app/data/models/auth_session.dart';
import 'package:tripbudget_app/data/models/user_profile.dart';

AuthSession _session() => const AuthSession(
  token: 'tok_abc',
  user: UserProfile(id: 'user_0001', name: 'Ana', email: 'ana@tripbudget.dev'),
);

void main() {
  test('start guarda token e usuário e notifica', () {
    final session = SessionController();
    var notifications = 0;
    session.addListener(() => notifications++);

    session.start(_session());

    expect(session.isSignedIn, isTrue);
    expect(session.token, 'tok_abc');
    expect(session.user!.name, 'Ana');
    expect(notifications, 1);
  });

  test('end descarta a sessão e registra o motivo', () {
    final session = SessionController()..start(_session());

    session.end(SessionEndReason.loggedOut);

    expect(session.isSignedIn, isFalse);
    expect(session.token, isNull);
    expect(session.user, isNull);
    expect(session.lastEndReason, SessionEndReason.loggedOut);
  });

  test('end repetido não notifica de novo nem troca o motivo', () {
    final session = SessionController()..start(_session());
    session.end(SessionEndReason.expired);

    var notifications = 0;
    session.addListener(() => notifications++);
    session.end(SessionEndReason.loggedOut);

    expect(notifications, 0);
    expect(session.lastEndReason, SessionEndReason.expired);
  });

  test('novo login limpa o motivo anterior', () {
    final session = SessionController()..start(_session());
    session.end(SessionEndReason.expired);

    session.start(_session());

    expect(session.lastEndReason, isNull);
  });
}
