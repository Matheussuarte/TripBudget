import 'json_map.dart';
import 'user_profile.dart';

/// Resposta de `POST /auth/login`.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  factory AuthSession.fromJson(JsonMap json) {
    return AuthSession(
      token: json['token'] as String,
      user: UserProfile.fromJson(json['user'] as JsonMap),
    );
  }

  final String token;
  final UserProfile user;
}
