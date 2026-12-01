import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/session/session_controller.dart';
import '../../data/repositories/auth_repository.dart';
import 'login_view.dart';
import 'login_view_model.dart';

/// Monta a Scene de Login: cria o ViewModel com as dependências recebidas
/// da raiz e entrega a View envolvida em ChangeNotifierProvider.
abstract final class LoginFactory {
  static Widget make({
    required AuthRepository authRepository,
    required SessionController session,
  }) {
    return ChangeNotifierProvider<LoginViewModel>(
      create: (_) =>
          LoginViewModel(authRepository: authRepository, session: session),
      child: const LoginView(),
    );
  }
}
