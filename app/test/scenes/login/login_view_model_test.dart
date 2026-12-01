import 'package:flutter_test/flutter_test.dart';
import 'package:tripbudget_app/core/failure.dart';
import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/core/session/session_controller.dart';
import 'package:tripbudget_app/scenes/login/login_view_model.dart';

import 'fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late SessionController session;
  late LoginViewModel viewModel;

  setUp(() {
    repository = FakeAuthRepository();
    session = SessionController();
    viewModel = LoginViewModel(authRepository: repository, session: session);
  });

  tearDown(() => viewModel.dispose());

  group('validação de apresentação', () {
    test('campos vazios mostram erro e não chamam a API', () async {
      await viewModel.submit();

      expect(viewModel.emailError, 'Informe seu e-mail.');
      expect(viewModel.passwordError, 'Informe sua senha.');
      expect(repository.loginCalls, isEmpty);
    });

    test('e-mail sem formato válido é rejeitado', () async {
      viewModel
        ..updateEmail('ana@')
        ..updatePassword('123456');

      await viewModel.submit();

      expect(viewModel.emailError, 'Informe um e-mail válido.');
      expect(repository.loginCalls, isEmpty);
    });

    test('digitar limpa o erro do campo', () async {
      await viewModel.submit();
      viewModel.updateEmail('ana@tripbudget.dev');

      expect(viewModel.emailError, isNull);
      expect(viewModel.passwordError, 'Informe sua senha.');
    });

    test(
      'e-mail é enviado sem espaços nas bordas; senha é preservada',
      () async {
        viewModel
          ..updateEmail('  ana@tripbudget.dev ')
          ..updatePassword(' 123456 ');

        final future = viewModel.submit();
        repository.complete(Success(FakeAuthRepository.session));
        await future;

        expect(repository.loginCalls.single.email, 'ana@tripbudget.dev');
        expect(repository.loginCalls.single.password, ' 123456 ');
      },
    );
  });

  group('envio', () {
    test('sucesso inicia a sessão e guarda token e usuário', () async {
      viewModel
        ..updateEmail('ana@tripbudget.dev')
        ..updatePassword('123456');

      final future = viewModel.submit();
      expect(viewModel.isSubmitting, isTrue);
      repository.complete(Success(FakeAuthRepository.session));
      await future;

      expect(session.isSignedIn, isTrue);
      expect(session.token, 'tok_fake');
      expect(viewModel.isSubmitting, isFalse);
      expect(viewModel.formError, isNull);
    });

    test(
      'credenciais inválidas mostram erro, sem sessão e sem aviso de expiração',
      () async {
        viewModel
          ..updateEmail('ana@tripbudget.dev')
          ..updatePassword('errada');

        final future = viewModel.submit();
        repository.complete(
          const Failure(AppFailure(FailureKind.invalidCredentials)),
        );
        await future;

        expect(viewModel.formError, 'E-mail ou senha incorretos.');
        expect(session.isSignedIn, isFalse);
        expect(viewModel.sessionNotice, isNull);
        expect(viewModel.isSubmitting, isFalse);
      },
    );

    test('falha de rede mostra mensagem de conexão', () async {
      viewModel
        ..updateEmail('ana@tripbudget.dev')
        ..updatePassword('123456');

      final future = viewModel.submit();
      repository.complete(const Failure(AppFailure(FailureKind.network)));
      await future;

      expect(viewModel.formError, contains('conectar'));
    });

    test('erro de campo do servidor aparece no campo correspondente', () async {
      viewModel
        ..updateEmail('ana@tripbudget.dev')
        ..updatePassword('123456');

      final future = viewModel.submit();
      repository.complete(
        const Failure(
          AppFailure(
            FailureKind.validation,
            fields: {'password': 'must not be empty'},
          ),
        ),
      );
      await future;

      expect(viewModel.passwordError, 'Verifique este campo.');
      expect(viewModel.formError, isNull);
    });

    test('envio duplicado enquanto espera resposta é ignorado', () async {
      viewModel
        ..updateEmail('ana@tripbudget.dev')
        ..updatePassword('123456');

      final first = viewModel.submit();
      final second = viewModel.submit();
      expect(repository.loginCalls, hasLength(1));

      repository.complete(Success(FakeAuthRepository.session));
      await Future.wait([first, second]);
      expect(repository.loginCalls, hasLength(1));
    });

    test('resposta chegando depois do descarte não quebra a tela', () async {
      final local = LoginViewModel(authRepository: repository, session: session)
        ..updateEmail('ana@tripbudget.dev')
        ..updatePassword('123456');

      final future = local.submit();
      local.dispose();
      repository.complete(
        const Failure(AppFailure(FailureKind.invalidCredentials)),
      );

      await expectLater(future, completes);
      expect(session.isSignedIn, isFalse);
    });
  });

  test(
    'aviso de sessão expirada aparece quando a sessão terminou por expiração',
    () {
      session.start(FakeAuthRepository.session);
      session.end(SessionEndReason.expired);

      final fresh = LoginViewModel(
        authRepository: repository,
        session: session,
      );
      addTearDown(fresh.dispose);

      expect(fresh.sessionNotice, 'Sua sessão expirou. Entre novamente.');
    },
  );
}
