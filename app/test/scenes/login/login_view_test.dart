import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/core/session/session_controller.dart';
import 'package:tripbudget_app/scenes/login/login_factory.dart';
import 'package:tripbudget_design_system/design_system.dart';

import 'fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late SessionController session;

  setUp(() {
    repository = FakeAuthRepository();
    session = SessionController();
  });

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: LoginFactory.make(authRepository: repository, session: session),
      ),
    );
  }

  testWidgets('mostra campos e botão Entrar', (tester) async {
    await pumpLogin(tester);

    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.textContaining('TripBudget'), findsOneWidget);
  });

  testWidgets('enviar vazio mostra erros de campo pt-BR', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.text('Entrar'));
    await tester.pump();

    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
    expect(repository.loginCalls, isEmpty);
  });

  testWidgets('credenciais inválidas mostram alerta e permanecem no Login', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.enterText(
      find.byType(TextFormField).first,
      'ana@tripbudget.dev',
    );
    await tester.enterText(find.byType(TextFormField).last, 'errada');
    await tester.tap(find.text('Entrar'));
    await tester.pump();

    repository.complete(
      const Failure(AppFailure(FailureKind.invalidCredentials)),
    );
    await tester.pump();

    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
    expect(session.isSignedIn, isFalse);
  });

  testWidgets('durante o envio o botão mostra carregamento e fica bloqueado', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.enterText(
      find.byType(TextFormField).first,
      'ana@tripbudget.dev',
    );
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.text('Entrar'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    repository.complete(Success(FakeAuthRepository.session));
    await tester.pumpAndSettle();
    expect(session.isSignedIn, isTrue);
  });

  testWidgets('exibe aviso quando a sessão anterior expirou', (tester) async {
    session.start(FakeAuthRepository.session);
    session.end(SessionEndReason.expired);

    await pumpLogin(tester);

    expect(find.text('Sua sessão expirou. Entre novamente.'), findsOneWidget);
  });
}
