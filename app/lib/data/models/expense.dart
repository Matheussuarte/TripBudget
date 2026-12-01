import 'civil_date.dart';
import 'json_map.dart';

/// Categorias de despesa (contrato §2). Os rótulos são os textos exibidos na UI.
enum ExpenseCategory {
  food('food', 'Alimentação'),
  transport('transport', 'Transporte'),
  accommodation('accommodation', 'Hospedagem'),
  leisure('leisure', 'Lazer');

  const ExpenseCategory(this.code, this.label);

  final String code;
  final String label;

  static ExpenseCategory fromCode(String code) {
    for (final category in values) {
      if (category.code == code) {
        return category;
      }
    }
    throw FormatException('Unknown expense category: $code');
  }
}

/// Despesa como retornada pela API. `tripName` é derivado do vínculo.
class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.tripName,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.notes,
  });

  factory Expense.fromJson(JsonMap json) {
    return Expense(
      id: json['id'] as String,
      tripId: json['tripId'] as String,
      tripName: json['tripName'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategory.fromCode(json['category'] as String),
      date: parseCivilDate(json['date'] as String),
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String tripId;
  final String tripName;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? notes;
}

/// Dados editáveis de uma despesa, usados em POST e PUT.
class ExpenseDraft {
  const ExpenseDraft({
    required this.tripId,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
  });

  final String tripId;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? notes;

  JsonMap toJson() => {
    'tripId': tripId,
    'description': description,
    'amount': amount,
    'category': category.code,
    'date': formatCivilDate(date),
    'notes': notes,
  };
}
