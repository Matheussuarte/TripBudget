import 'dart:async';

import 'package:tripbudget_app/core/result.dart';
import 'package:tripbudget_app/data/models/auth_session.dart';
import 'package:tripbudget_app/data/models/user_profile.dart';
import 'package:tripbudget_app/data/repositories/auth_repository.dart';

/// Repositório falso: cada chamada de login espera uma resposta programada.
class FakeAuthRepository implements AuthRepository {
  final List<({String email, String password})> loginCalls = [];
  final List<Completer<Result<AuthSession>>> _pending = [];

  static const session = AuthSession(
    token: 'tok_fake',
    user: UserProfile(
      id: 'user_0001',
      name: 'Ana',
      email: 'ana@tripbudget.dev',
    ),
  );

  /// Completa a chamada mais antiga que ainda não foi respondida.
  void complete(Result<AuthSession> result) {
    _pending.removeAt(0).complete(result);
  }

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) {
    loginCalls.add((email: email, password: password));
    final completer = Completer<Result<AuthSession>>();
    _pending.add(completer);
    return completer.future;
  }

  @override
  Future<Result<void>> logout() async => Success<void>(null);
}
