import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripbudget_app/app.dart';
import 'package:tripbudget_app/core/app_dependencies.dart';
import 'package:tripbudget_app/scenes/login/login_factory.dart';
import 'package:tripbudget_app/scenes/shell/main_shell.dart';

import 'fakes/fakes.dart';

/// Servidor falso com as rotas usadas pelo fluxo de login, Home e Viagens.
http.Response _route(http.Request request) {
  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  final path = request.url.path;
  if (request.method == 'POST' && path == '/auth/login') {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    if (body['password'] != '123456') {
      return json({
        'error': {'code': 'invalid_credentials', 'message': 'x'},
      }, 401);
    }
    return json({
      'token': 'tok_flow',
      'user': {'id': 'user_0001', 'name': 'Ana', 'email': 'ana@tripbudget.dev'},
    });
  }
  if (request.method == 'POST' && path == '/auth/logout') {
    return http.Response('', 204);
  }
  if (path == '/summary') {
    return json({
      'totalBudget': 5000,
      'totalSpent': 1200,
      'available': 3800,
      'usedPercentage': 24,
      'tripCount': 1,
      'expenseCount': 1,
    });
  }
  if (path == '/viagens') {
    return json([tripJson(totalSpent: 1200, usedPercentage: 24)]);
  }
  return json({
    'error': {'code': 'not_found', 'message': 'x'},
  }, 404);
}

void main() {
  setUpAll(initTestLocales);

  testWidgets(
    'login leva à Home com dados; aba Viagens; logout volta ao Login',
    (tester) async {
      final dependencies = AppDependencies.create(
        baseUrl: Uri.parse('http://localhost:8080'),
        httpClient: MockClient((request) async => _route(request)),
      );
      addTearDown(dependencies.dispose);

      await tester.pumpWidget(
        TripBudgetApp(
          dependencies: dependencies,
          signedOutBuilder: (_) => LoginFactory.make(
            authRepository: dependencies.authRepository,
            session: dependencies.session,
          ),
          signedInBuilder: (_) =>
              MainShell(coordinator: dependencies.navigator),
        ),
      );

      // Login.
      await tester.enterText(
        find.byType(TextFormField).first,
        'ana@tripbudget.dev',
      );
      await tester.enterText(find.byType(TextFormField).last, '123456');
      await tester.tap(find.text('Entrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Home com resumo e viagem recente.
      expect(find.text('Planeje sua próxima viagem'), findsOneWidget);
      expect(find.text('Férias do Rio'), findsOneWidget);
      expect(find.text('Minhas viagens'), findsOneWidget);

      // Aba Viagens pela barra inferior.
      await tester.tap(find.text('Viagens'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.text('Acompanhe seu orçamento e organize seus gastos.'),
        findsWidgets,
      );
      expect(find.text('Férias do Rio'), findsOneWidget);

      // Logout pela barra superior da Home.
      await tester.tap(find.text('Início'));
      await tester.pump();
      await tester.tap(find.byTooltip('Sair'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Entrar'), findsOneWidget);
      expect(find.text('Planeje sua próxima viagem'), findsNothing);
      expect(dependencies.session.isSignedIn, isFalse);
    },
  );

  testWidgets('expiração de sessão em rota protegida volta ao Login', (
    tester,
  ) async {
    var expire = false;
    final dependencies = AppDependencies.create(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((request) async {
        if (expire && request.url.path == '/viagens') {
          return http.Response(
            jsonEncode({
              'error': {'code': 'token_expired', 'message': 'x'},
            }),
            401,
          );
        }
        return _route(request);
      }),
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(
      TripBudgetApp(
        dependencies: dependencies,
        signedOutBuilder: (_) => LoginFactory.make(
          authRepository: dependencies.authRepository,
          session: dependencies.session,
        ),
        signedInBuilder: (_) => MainShell(coordinator: dependencies.navigator),
      ),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'ana@tripbudget.dev',
    );
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Planeje sua próxima viagem'), findsOneWidget);

    expire = true;
    await tester.tap(find.text('Viagens'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Sua sessão expirou. Entre novamente.'), findsOneWidget);
  });
}
