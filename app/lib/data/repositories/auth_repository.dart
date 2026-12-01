import '../../core/http/api_client.dart';
import '../../core/http/json_decode.dart';
import '../../core/result.dart';
import '../models/auth_session.dart';

/// Autenticação. Interface para que Scenes e testes usem uma implementação falsa.
abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> logout();
}

class HttpAuthRepository implements AuthRepository {
  const HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    final result = await _api.send(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
      requiresAuth: false,
    );
    return switch (result) {
      Success(:final value) => decodeJson(value, AuthSession.fromJson),
      Failure(:final failure) => Failure<AuthSession>(failure),
    };
  }

  @override
  Future<Result<void>> logout() async {
    final result = await _api.send('POST', '/auth/logout');
    return switch (result) {
      Success() => Success<void>(null),
      Failure(:final failure) => Failure<void>(failure),
    };
  }
}
