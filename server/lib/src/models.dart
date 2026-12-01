import 'civil_date.dart';
import 'json.dart';
import 'money.dart';

/// Códigos estáveis de categorias (contrato §2).
const tripCategories = ['leisure', 'business'];
const expenseCategories = ['accommodation', 'food', 'transport', 'leisure'];
const tripStatusFilters = ['upcoming', 'inProgress', 'completed'];

/// Status calculado a partir das datas; nunca persistido (RN13).
enum TripStatus { upcoming, inProgress, completed }

extension TripStatusWireName on TripStatus {
  String get wireName => switch (this) {
    TripStatus.upcoming => 'upcoming',
    TripStatus.inProgress => 'inProgress',
    TripStatus.completed => 'completed',
  };
}

/// Limites inclusivos: antes do início é upcoming; depois do fim, completed.
TripStatus tripStatusOn({
  required DateTime start,
  required DateTime end,
  required DateTime today,
}) {
  if (today.isBefore(start)) {
    return TripStatus.upcoming;
  }
  if (today.isAfter(end)) {
    return TripStatus.completed;
  }
  return TripStatus.inProgress;
}

/// Texto opcional: espaços removidos; vazio vira null.
String? optionalText(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Perfil público do usuário, sem senha.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
  });

  factory UserProfile.fromJson(JsonMap json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }

  final String id;
  final String name;
  final String email;

  JsonMap toJson() => {'id': id, 'name': name, 'email': email};
}

/// Viagem armazenada na sessão. Imutável: cópias de sessão não compartilham
/// estado com o seed.
class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budgetCents,
    required this.category,
    required this.description,
  });

  /// Lê seed ou payload de escrita. Para escrita, [id] é gerado pelo servidor.
  /// Os dados já devem ter passado por `validateTripPayload`.
  factory Trip.fromJson(JsonMap json, {String? id}) {
    return Trip(
      id: id ?? json['id'] as String,
      name: (json['name'] as String).trim(),
      destination: (json['destination'] as String).trim(),
      startDate: parseCivilDate(json['startDate'])!,
      endDate: parseCivilDate(json['endDate'])!,
      budgetCents: amountToCents(json['budget'])!,
      category: json['category'] as String,
      description: optionalText(json['description']),
    );
  }

  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final int budgetCents;
  final String category;
  final String? description;

  TripStatus statusOn(DateTime today) =>
      tripStatusOn(start: startDate, end: endDate, today: today);

  /// Resposta com campos derivados calculados no momento da leitura (RN18).
  JsonMap toJson({required int spentCents, required TripStatus status}) {
    final availableCents = budgetCents - spentCents;
    return {
      'id': id,
      'name': name,
      'destination': destination,
      'startDate': formatCivilDate(startDate),
      'endDate': formatCivilDate(endDate),
      'budget': centsToAmount(budgetCents),
      'category': category,
      'description': description,
      'status': status.wireName,
      'totalSpent': centsToAmount(spentCents),
      'available': centsToAmount(availableCents),
      'usedPercentage': usedPercentageOf(spentCents, budgetCents),
    };
  }
}

/// Despesa armazenada na sessão, vinculada a uma viagem.
class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.description,
    required this.amountCents,
    required this.category,
    required this.date,
    required this.notes,
  });

  /// Lê seed ou payload de escrita. Os dados já devem ter passado por
  /// `validateExpensePayload`.
  factory Expense.fromJson(JsonMap json, {String? id}) {
    return Expense(
      id: id ?? json['id'] as String,
      tripId: json['tripId'] as String,
      description: (json['description'] as String).trim(),
      amountCents: amountToCents(json['amount'])!,
      category: json['category'] as String,
      date: parseCivilDate(json['date'])!,
      notes: optionalText(json['notes']),
    );
  }

  final String id;
  final String tripId;
  final String description;
  final int amountCents;
  final String category;
  final DateTime date;
  final String? notes;

  JsonMap toJson({required String tripName}) {
    return {
      'id': id,
      'tripId': tripId,
      'tripName': tripName,
      'description': description,
      'amount': centsToAmount(amountCents),
      'category': category,
      'date': formatCivilDate(date),
      'notes': notes,
    };
  }
}
