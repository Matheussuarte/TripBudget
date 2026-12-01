import 'civil_date.dart';
import 'json_map.dart';

/// Categorias de viagem (contrato §2). Os rótulos são os textos exibidos na UI.
enum TripCategory {
  leisure('leisure', 'Viagem a lazer'),
  business('business', 'Viagem a trabalho');

  const TripCategory(this.code, this.label);

  final String code;
  final String label;

  static TripCategory fromCode(String code) {
    for (final category in values) {
      if (category.code == code) {
        return category;
      }
    }
    throw FormatException('Unknown trip category: $code');
  }
}

/// Status calculado pelo servidor a partir das datas; nunca é enviado.
enum TripStatus {
  upcoming('upcoming'),
  inProgress('inProgress'),
  completed('completed');

  const TripStatus(this.code);

  final String code;

  static TripStatus fromCode(String code) {
    for (final status in values) {
      if (status.code == code) {
        return status;
      }
    }
    throw FormatException('Unknown trip status: $code');
  }
}

/// Viagem como retornada pela API, com campos derivados somente leitura.
class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.category,
    required this.description,
    required this.status,
    required this.totalSpent,
    required this.available,
    required this.usedPercentage,
  });

  factory Trip.fromJson(JsonMap json) {
    return Trip(
      id: json['id'] as String,
      name: json['name'] as String,
      destination: json['destination'] as String,
      startDate: parseCivilDate(json['startDate'] as String),
      endDate: parseCivilDate(json['endDate'] as String),
      budget: (json['budget'] as num).toDouble(),
      category: TripCategory.fromCode(json['category'] as String),
      description: json['description'] as String?,
      status: TripStatus.fromCode(json['status'] as String),
      totalSpent: (json['totalSpent'] as num).toDouble(),
      available: (json['available'] as num).toDouble(),
      usedPercentage: (json['usedPercentage'] as num).toDouble(),
    );
  }

  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final TripCategory category;
  final String? description;
  final TripStatus status;
  final double totalSpent;
  final double available;
  final double usedPercentage;
}

/// Dados editáveis de uma viagem, usados em POST e PUT. Não inclui id nem campos derivados.
class TripDraft {
  const TripDraft({
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.category,
    this.description,
  });

  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final TripCategory category;
  final String? description;

  JsonMap toJson() => {
    'name': name,
    'destination': destination,
    'startDate': formatCivilDate(startDate),
    'endDate': formatCivilDate(endDate),
    'budget': budget,
    'category': category.code,
    'description': description,
  };
}
