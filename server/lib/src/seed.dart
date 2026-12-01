import 'dart:convert';
import 'dart:io';

import 'json.dart';
import 'models.dart';

/// Um usuário do seed, com senha e os dados iniciais da sua sessão.
class SeedUser {
  const SeedUser({
    required this.profile,
    required this.password,
    required this.trips,
    required this.expenses,
  });

  factory SeedUser.fromJson(JsonMap json) {
    return SeedUser(
      profile: UserProfile.fromJson(json),
      password: json['password'] as String,
      trips: _parseList(json['trips'], Trip.fromJson),
      expenses: _parseList(json['expenses'], Expense.fromJson),
    );
  }

  final UserProfile profile;

  /// Senha fictícia de desenvolvimento. Nunca é devolvida em respostas.
  final String password;
  final List<Trip> trips;
  final List<Expense> expenses;
}

/// Dados iniciais carregados de `seed.json`.
class Seed {
  const Seed(this.users);

  factory Seed.fromJson(JsonMap json) {
    return Seed(
      (json['users'] as List<dynamic>)
          .map((item) => SeedUser.fromJson(item as JsonMap))
          .toList(),
    );
  }

  factory Seed.fromString(String contents) {
    return Seed.fromJson(jsonDecode(contents) as JsonMap);
  }

  factory Seed.fromFile(File file) => Seed.fromString(file.readAsStringSync());

  final List<SeedUser> users;

  SeedUser? findByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final user in users) {
      if (user.profile.email.toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  /// Maior número usado em ids `trip_NNNN`; os próximos partem daqui.
  int get maxTripNumber {
    var max = 0;
    for (final user in users) {
      for (final trip in user.trips) {
        max = _max(max, _numberOf(trip.id));
      }
    }
    return max;
  }

  /// Maior número usado em ids `exp_NNNN`; os próximos partem daqui.
  int get maxExpenseNumber {
    var max = 0;
    for (final user in users) {
      for (final expense in user.expenses) {
        max = _max(max, _numberOf(expense.id));
      }
    }
    return max;
  }
}

List<T> _parseList<T>(Object? raw, T Function(JsonMap) parse) {
  final items = raw as List<dynamic>? ?? const [];
  return items.map((item) => parse(item as JsonMap)).toList();
}

int _numberOf(String id) => int.tryParse(id.split('_').last) ?? 0;

int _max(int a, int b) => a > b ? a : b;
