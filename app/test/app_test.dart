import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripbudget_app/app.dart';
import 'package:tripbudget_app/core/app_dependencies.dart';
import 'package:tripbudget_app/core/session/session_controller.dart';
import 'package:tripbudget_app/data/models/auth_session.dart';
import 'package:tripbudget_app/data/models/user_profile.dart';

AuthSession _session() => const AuthSession(
  token: 'tok_abc',
  user: UserProfile(id: 'user_0001', name: 'Ana', email: 'ana@tripbudget.dev'),
);

void main() {
  testWidgets('sem sessão mostra Login; ao entrar, mostra a área protegida', (
    tester,
  ) async {
    final dependencies = AppDependencies.create(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((_) async => http.Response('', 500)),
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(
      TripBudgetApp(
        dependencies: dependencies,
        signedOutBuilder: (_) => const Text('area-login'),
        signedInBuilder: (_) => const Text('area-protegida'),
      ),
    );
    expect(find.text('area-login'), findsOneWidget);
    expect(find.text('area-protegida'), findsNothing);

    dependencies.session.start(_session());
    await tester.pump();
    expect(find.text('area-protegida'), findsOneWidget);
    expect(find.text('area-login'), findsNothing);
  });

  testWidgets('expiração de sessão volta para o Login', (tester) async {
    final dependencies = AppDependencies.create(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((_) async => http.Response('', 500)),
    );
    addTearDown(dependencies.dispose);
    dependencies.session.start(_session());

    await tester.pumpWidget(
      TripBudgetApp(
        dependencies: dependencies,
        signedOutBuilder: (_) => const Text('area-login'),
        signedInBuilder: (_) => const Text('area-protegida'),
      ),
    );
    expect(find.text('area-protegida'), findsOneWidget);

    dependencies.session.end(SessionEndReason.expired);
    await tester.pump();

    expect(find.text('area-login'), findsOneWidget);
    expect(dependencies.session.lastEndReason, SessionEndReason.expired);
  });
}
