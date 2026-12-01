import 'json_map.dart';

/// Totais de toda a sessão (`GET /summary`), sem filtros.
class FinancialSummary {
  const FinancialSummary({
    required this.totalBudget,
    required this.totalSpent,
    required this.available,
    required this.usedPercentage,
    required this.tripCount,
    required this.expenseCount,
  });

  factory FinancialSummary.fromJson(JsonMap json) {
    return FinancialSummary(
      totalBudget: (json['totalBudget'] as num).toDouble(),
      totalSpent: (json['totalSpent'] as num).toDouble(),
      available: (json['available'] as num).toDouble(),
      usedPercentage: (json['usedPercentage'] as num).toDouble(),
      tripCount: json['tripCount'] as int,
      expenseCount: json['expenseCount'] as int,
    );
  }

  final double totalBudget;
  final double totalSpent;
  final double available;
  final double usedPercentage;
  final int tripCount;
  final int expenseCount;
}
