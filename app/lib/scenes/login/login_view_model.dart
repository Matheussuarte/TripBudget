import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/result.dart';
import '../../core/session/session_controller.dart';
import '../../data/repositories/auth_repository.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Validação de apresentação: campos vazios e formato de e-mail.
/// A validação autoritativa continua no servidor (RN15).
Map<String, String> validateLoginInput({
  required String email,
  required String password,
}) {
  final trimmedEmail = email.trim();
  return {
    if (trimmedEmail.isEmpty)
      'email': 'Informe seu e-mail.'
    else if (!_emailPattern.hasMatch(trimmedEmail))
      'email': 'Informe um e-mail válido.',
    if (password.isEmpty) 'password': 'Informe sua senha.',
  };
}

/// Estado da tela de Login. Não usa BuildContext nem Navigator: ao entrar,
/// a sessão muda e o SessionGate troca a área exibida.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this.authRepository, required this.session});

  final AuthRepository authRepository;
  final SessionController session;

  String _email = '';
  String _password = '';
  bool _isSubmitting = false;
  bool _disposed = false;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  String get email => _email;
  String get password => _password;
  bool get isSubmitting => _isSubmitting;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get formError => _formError;

  /// Aviso exibido quando a sessão anterior expirou.
  String? get sessionNotice => session.lastEndReason == SessionEndReason.expired
      ? 'Sua sessão expirou. Entre novamente.'
      : null;

  void updateEmail(String value) {
    _email = value;
    _emailError = null;
    _formError = null;
    _notify();
  }

  void updatePassword(String value) {
    _password = value;
    _passwordError = null;
    _formError = null;
    _notify();
  }

  Future<void> submit() async {
    if (_isSubmitting) {
      return;
    }

    final errors = validateLoginInput(email: _email, password: _password);
    if (errors.isNotEmpty) {
      _emailError = errors['email'];
      _passwordError = errors['password'];
      _notify();
      return;
    }

    _isSubmitting = true;
    _formError = null;
    _notify();

    final result = await authRepository.login(
      email: _email.trim(),
      password: _password,
    );

    _isSubmitting = false;
    switch (result) {
      case Success(:final value):
        // A sessão aceita o login; o SessionGate troca para a área protegida.
        session.start(value);
        _notify();
      case Failure(:final failure):
        if (_disposed) {
          return;
        }
        _applyFailure(failure);
        _notify();
    }
  }

  void _applyFailure(AppFailure failure) {
    if (failure.kind == FailureKind.validation) {
      // Erros de campo do servidor aparecem junto ao campo correspondente.
      if (failure.fields.containsKey('email')) {
        _emailError = 'Verifique este campo.';
      }
      if (failure.fields.containsKey('password')) {
        _passwordError = 'Verifique este campo.';
      }
      if (failure.fields.keys.every(
        (key) => key == 'email' || key == 'password',
      )) {
        return;
      }
    }
    _formError = failure.message;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
